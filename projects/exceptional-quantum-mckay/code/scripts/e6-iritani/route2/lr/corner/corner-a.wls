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
(* corner-a.wls -- agent corner, item 2(a): the isolated corners (models A1 and A2), exact in h.
   A1  exact identities between the Beta forms (what the derivations give) and the Laurent x Gamma-ratio forms (symbolic + 60-digit spot checks);
   A2  quadrature of the DEFINITIONS (conventions.md sec. 4) at four complex h with -1/2 < Re h < 0 (and a fifth, Re h = -13/10, for the
       outward thimbles), against the closed forms, tolerance 1e-30 relative (fixed in advance):
         K_A1, K_A2 (canonical outward), K_A1^in, K_A2^in (inward), passages P_A1[T_L], P_A1[T_s], P_A2[T_1], P_A2[T_2], P_A2[T_3] (gap 0).
       Finite parts: NIntegrate (60 digits) on the finite range; the FP ends by the exact Puiseux series of the model roots, term by term
       (top: continuation from Re h < 0; bottom: from Re h > 0), see corner-lib.wl;
   A3  the contour relations between them (derived by sliding the ell-line), checked on the quadrature values;
   A4  controls: a wrong exponent pair, a wrong branch of log lambda, the outward prefactor for the inward piece, a wrong power of q. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr/corner/corner-lib.wl"];
Print["corner-a.wls   ", DateString[]];

section["A1  exact identities: Beta forms = Laurent polynomial x G1 or G2"];
Module[{ok = True, keys = Keys[cfL], hh, rnd, ratios},
  Do[Module[{r = FullSimplify[FunctionExpand[cfB[k][hh]/cfL[k][hh]]]}, Print["  ", StringPadRight[k, 7], " Beta form / Laurent form, FullSimplify: ", InputForm[r]];
     If[r =!= 1, ok = False]], {k, keys}];
  Print["  (FullSimplify proves all nine identities: ", ok, ")"];
  SeedRandom[20260929];
  rnd = Table[RandomReal[{-3, 3}, WorkingPrecision -> 60] + I RandomReal[{-2, 2}, WorkingPrecision -> 60], {12}];
  ratios = Flatten[Table[Abs[cfB[k][h0]/cfL[k][h0] - 1], {k, keys}, {h0, rnd}]];
  Print["  max |Beta/Laurent - 1| over 12 random complex h (60 digits): ", sfE[Max[ratios]]];
  chk["A1: the Beta and Laurent forms agree to 1e-45 at 12 random complex h (all nine integrals)", Max[ratios] < 10^-45]];

section["A2  quadrature of the definitions"];
hs = {-1/50 - I, -3/10 + I/5, -2/5 + 7 I/10, -1/8 - 3 I/2};
hOut = -13/10 + 2 I/5;
Kser = 60;
(* A1 top: T = y/eps, eps = sigma^(-1/2), lambda = c sigma:  y^2 - eps y - c = 0; Phi = 2 log T - ell *)
pyA1top[c_] := Function[{y, ee}, y^2 - ee y - c];
(* A1 bottom (m = 1): T_L = y (p = 0): y^2 - y - c mu = 0 (y0 = 1);  T_s = mu y (p = 1): mu y^2 - y - c = 0 (y0 = -c) *)
pyA1botL[c_] := Function[{y, mu}, y^2 - y - c mu];
pyA1bots[c_] := Function[{y, mu}, mu y^2 - y - c];
(* A2 top: T = y/eps, eps = sigma^(-1/3): y^3 - eps y^2 + c = 0 *)
pyA2top[c_] := Function[{y, ee}, y^3 - ee y^2 + c];
(* A2 bottom (m = 2, mu = sqrt sigma): T_1 = y (p = 0): y^3 - y^2 + c mu^2 = 0 (y0 = 1);  T_2,3 = mu y (p = 1): mu y^3 - y^2 + c = 0 (y0 = +-sqrt c) *)
pyA2bot1[c_] := Function[{y, mu}, y^3 - y^2 + c mu^2];
pyA2bot23[c_] := Function[{y, mu}, mu y^3 - y^2 + c];
cubeRootsOf[w_] := Table[N[Abs[w]^(1/3) Exp[I (Arg[w] + 2 Pi k)/3], 100], {k, 0, 2}];

(* ---- K_A1: lambda = -s/4, log lambda = log(s/4) + i pi, T with Im T > 0; s = 1 + u^2 ---- *)
kA1num[h_, logc_: (-Log[4] + I Pi)] := Module[{c = -1/4, f, U2 = 8, s2, main, T2},
   f[u_?NumericQ] := Module[{s = 1 + u^2, T}, T = First[SortBy[rootsA1[c s], -Im[#] &]]; Exp[h (logc + Log[s])] omA1[T] c 2 u];
   main = nint[f, {0, 1/4, 1/2, 1, 2, 4, U2}];
   s2 = 1 + U2^2; T2 = First[SortBy[rootsA1[N[c s2, wp + 20]], -Im[#] &]];
   main + topTail[h, logc, 2, {{2, pyA1top[c], {N[Sqrt[c], 100], -N[Sqrt[c], 100]}, T2}}, -1, s2, Kser]];
(* ---- K_A2: lambda = 4 s/27 (real log), Ta = Im > 0 of the non-real pair ---- *)
pairA2[lam_] := Module[{rts = rootsA2[lam]}, SortBy[Take[SortBy[rts, -Re[#] &], 2], -Im[#] &]];
kA2num[h_] := Module[{c = 4/27, logc = Log[4/27], f, U2 = 8, s2, main, pr},
   f[u_?NumericQ] := Module[{s = 1 + u^2, p}, p = pairA2[c s]; Exp[h (logc + Log[s])] (dlA2[p[[1]]] - dlA2[p[[2]]]) c 2 u];
   main = nint[f, {0, 1/4, 1/2, 1, 2, 4, U2}];
   s2 = 1 + U2^2; pr = pairA2[N[c s2, wp + 20]];
   main + topTail[h, logc, 3, {{1, pyA2top[c], cubeRootsOf[-c], pr[[1]]}, {-1, pyA2top[c], cubeRootsOf[-c], pr[[2]]}}, 0, s2, Kser]];
(* ---- inward pieces: s from 1 down to 0; K^in = -(int_0^s1 [FP series] + int_s1^1 [numeric, s = 1 - u^2]) ---- *)
kInNum[h_, model_] := Module[{c, logc, f, top, bot, s1, rts1},
   If[model === "A1",
    c = -1/4; logc = -Log[4] + I Pi; s1 = 1/10;
    f[s_?NumericQ] := Module[{T = First[SortBy[rootsA1[c s], -Re[#] &]]}, Exp[h (logc + Log[s])] omA1[T] c];
    rts1 = First[SortBy[rootsA1[N[c s1, wp + 20]], -Re[#] &]];
    bot = bottomFP[h, logc, 1, {{2, 0, pyA1botL[c], {N[1, 100]}, rts1}}, -1, s1, Kser],
    c = 4/27; logc = Log[4/27]; s1 = 1/100;
    f[s_?NumericQ] := Module[{rts = SortBy[Re[rootsA2[c s]], -# &]}, Exp[h (logc + Log[s])] (dlA2[rts[[1]]] - dlA2[rts[[2]]]) c];
    rts1 = SortBy[Re[rootsA2[N[c s1, wp + 20]]], -# &];
    bot = bottomFP[h, logc, 2, {{1, 0, pyA2bot1[c], {N[1, 100]}, rts1[[1]]}, {-1, 1, pyA2bot23[c], {N[Sqrt[c], 100], -N[Sqrt[c], 100]}, rts1[[2]]}}, 0, s1, Kser]];
   top = nint[Function[u, f[1 - u^2] 2 u], {0, 1/4, 1/2, 3/4, Sqrt[1 - s1]}];
   -(top + bot)];
(* ---- passages, gap 0 ---- *)
(* A1: lambda = sigma > 0 (log real); sheet T_L (Re T > 1/2) or T_s (Re T < 1/2) *)
pA1num[h_, sheet_] := Module[{f, s1 = 1/40, s2 = 64, bot, mid, pick, T1, T2},
   pick = If[sheet === "L", First[SortBy[#, -Re[#] &]] &, First[SortBy[#, Re[#] &]] &];
   f[s_?NumericQ] := Module[{T = pick[rootsA1[s]]}, Exp[h Log[s]] omA1[T]];
   T1 = pick[rootsA1[N[s1, wp + 20]]]; T2 = pick[rootsA1[N[s2, wp + 20]]];
   bot = If[sheet === "L", bottomFP[h, 0, 1, {{2, 0, pyA1botL[1], {N[1, 100]}, T1}}, -1, s1, Kser],
     bottomFP[h, 0, 1, {{2, 1, pyA1bots[1], {N[-1, 100]}, T1}}, -1, s1, Kser]];
   mid = nint[f, {s1, 1/4, 1, 4, 16, s2}];
   bot + mid + topTail[h, 0, 2, {{2, pyA1top[1], {N[1, 100], N[-1, 100]}, T2}}, -1, s2, Kser]];
(* A2: lambda = -sigma (log lambda = log sigma + i pi); sheet 1 (real root), 2 (Im > 0), 3 (Im < 0) *)
pA2num[h_, sheet_] := Module[{c = -1, logc = I Pi, f, s1 = 1/1000, s2 = 64, bot, mid, pick, T1, T2},
   pick = Switch[sheet, 1, First[SortBy[#, Abs[Im[#]] &]] &, 2, First[SortBy[#, -Im[#] &]] &, 3, First[SortBy[#, Im[#] &]] &];
   f[s_?NumericQ] := Module[{T = pick[rootsA2[c s]]}, Exp[h (logc + Log[s])] dlA2[T] c];
   T1 = pick[rootsA2[N[c s1, wp + 20]]]; T2 = pick[rootsA2[N[c s2, wp + 20]]];
   bot = If[sheet === 1, bottomFP[h, logc, 2, {{1, 0, pyA2bot1[c], {N[1, 100]}, T1}}, 0, s1, Kser],
     bottomFP[h, logc, 2, {{1, 1, pyA2bot23[c], {N[I, 100], N[-I, 100]}, T1}}, 0, s1, Kser]];
   mid = nint[f, {s1, 1/100, 1/10, 1, 4, 16, s2}];
   bot + mid + topTail[h, logc, 3, {{1, pyA2top[c], cubeRootsOf[-c], T2}}, 0, s2, Kser]];

res = <||>;
Do[Module[{t0 = AbsoluteTime[], v},
   v = <|"KA1" -> kA1num[h], "KA2" -> kA2num[h], "KA1in" -> kInNum[h, "A1"], "KA2in" -> kInNum[h, "A2"],
     "PA1L" -> pA1num[h, "L"], "PA1s" -> pA1num[h, "s"], "PA2_1" -> pA2num[h, 1], "PA2_2" -> pA2num[h, 2], "PA2_3" -> pA2num[h, 3]|>;
   res[h] = v;
   Print["  h = ", InputForm[h], "   (", Round[AbsoluteTime[] - t0, 0.1], " s)"];
   Do[Print["     ", StringPadRight[k, 6], " quadrature ", s12[v[k]], "   closed form ", s12[cfL[k][h]], "   rel. error ", sfE[relErr[v[k], cfL[k][h]]],
      "  (tracked precision ", Round[Precision[v[k]]], ")"], {k, Keys[v]}]],
  {h, hs}];
Module[{t0 = AbsoluteTime[]}, res[hOut] = <|"KA1" -> kA1num[hOut], "KA2" -> kA2num[hOut]|>;
  Print["  h = ", InputForm[hOut], " (outward thimbles only)   (", Round[AbsoluteTime[] - t0, 0.1], " s)"];
  Do[Print["     ", StringPadRight[k, 6], " quadrature ", s12[res[hOut][k]], "   closed form ", s12[cfL[k][hOut]], "   rel. error ", sfE[relErr[res[hOut][k], cfL[k][hOut]]],
     "  (tracked precision ", Round[Precision[res[hOut][k]]], ")"], {k, {"KA1", "KA2"}}]];
worst = Max[Flatten[Table[relErr[res[h][k], cfL[k][h]], {h, Keys[res]}, {k, Keys[res[h]]}]]];
Print["  worst relative error (fixed-precision difference of the stored digits) over all integrals and h: ", sfE[worst],
  ";  smallest tracked precision: ", Round[Min[Flatten[Table[Precision[res[h][k]], {h, Keys[res]}, {k, Keys[res[h]]}]]]]];
Do[chk["A2: " <> k <> " = " <> ToString[InputForm[cfL[k][hh]]] <> " to 1e-30 at every tested h (tracked precision >= 35)",
   AllTrue[Select[Keys[res], KeyExistsQ[res[#], k] &], relErr[res[#][k], cfL[k][#]] < 10^-30 && Precision[res[#][k]] >= 35 &]], {k, Keys[cfL]}];

section["A3  contour relations (derived by sliding the ell-line; checked on the quadrature values)"];
rel = Table[Module[{v = res[h], q = qq[h]},
    {relErr[v["KA1"] - v["KA1in"], v["PA1L"]],                                      (* P_A1[T_L] = K_A1 - K_A1^in *)
     relErr[-v["PA1s"], v["PA1L"]],                                                 (* T_s = 1 - T_L *)
     relErr[-(q^2 - 1) v["PA1L"]/2, v["KA1"]],                                      (* hairpin around o_0 on T_L = P_1 - P_0 = -2 K_A1 *)
     relErr[-(v["PA2_2"] + v["PA2_3"]), v["PA2_1"]],                                (* sum of the three sheets = FP of pure d log lambda = 0 *)
     relErr[-(v["PA2_1"] - v["PA2_2"]) - v["KA2in"], v["KA2"]]}], {h, hs}];
Print["  relative residuals {P[T_L] = K - K^in, P[T_s] = -P[T_L], (q^2-1) P[T_L] = -2 K_A1, sum_i P_A2[T_i] = 0, P[T_1] - P[T_2] = -(K_A2 + K_A2^in)}:"];
Do[Print["    h = ", InputForm[hs[[i]]], ": ", sfE /@ rel[[i]]], {i, Length[hs]}];
chk["A3: all five contour relations hold to 1e-30 at every h", Max[rel] < 10^-30];

section["A4  controls"];
(* control criterion (run 2, fixed before the run): the wrong formula must FAIL the 1e-30 check, by at least ten orders of magnitude
   (relative miss > 1e-20) at every tested h.  Run 1 used "> 1e-3", which the inward-prefactor control missed at h = -1/8 - 3i/2:
   (q^2+1)/(q^2-1) - 1 = 2/(q^2-1) has modulus 1.6e-4 there (|q|^2 = e^{3 pi}); see logs/corner-a-run1.log. *)
ctrl["wrong exponent pair: K_A1 against (q^2 - 1) G2 (the (-4,6) Gamma ratio) misses by > 1e-20 at every h",
  AllTrue[hs, relErr[res[#]["KA1"], (qq[#]^2 - 1) G2[#]] > 10^-20 &]];
ctrl["wrong exponent pair: K_A2 against (q^2 - q^-2) G1 misses by > 1e-20 at every h", AllTrue[hs, relErr[res[#]["KA2"], (qq[#]^2 - qq[#]^-2) G1[#]] > 10^-20 &]];
Module[{wb = Table[kA1num[h, -Log[4] - I Pi], {h, hs}]},
  Print["  K_A1 with the other lift log lambda = log(s/4) - i pi: rel. miss of the closed form = ", sfE /@ Table[relErr[wb[[i]], cfL["KA1"][hs[[i]]]], {i, Length[hs]}]];
  ctrl["wrong branch: K_A1 with log lambda = log(s/4) - i pi misses the closed form by > 1e-20 at every h", AllTrue[Range[Length[hs]], relErr[wb[[#]], cfL["KA1"][hs[[#]]]] > 10^-20 &]]];
Print["  K_A1^in against the outward prefactor (q^2 - 1) G1: rel. miss = ", sfE /@ Table[relErr[res[h]["KA1in"], (qq[h]^2 - 1) G1[h]], {h, hs}]];
ctrl["the outward prefactor (q^2 - 1) G1 for the inward piece K_A1^in misses by > 1e-20 at every h", AllTrue[hs, relErr[res[#]["KA1in"], (qq[#]^2 - 1) G1[#]] > 10^-20 &]];
ctrl["a wrong power of q: P_A2[T_2] against G2 (q^0 instead of q^2) misses by > 1e-20 at every h", AllTrue[hs, relErr[res[#]["PA2_2"], G2[#]] > 10^-20 &]];
ctrl["the canonical half of K_A2 against the inward prefactor (q^2 + 1 + q^-2) G2 misses by > 1e-20 at every h", AllTrue[hs, relErr[res[#]["KA2"], (qq[#]^2 + 1 + qq[#]^-2) G2[#]] > 10^-20 &]];

Global`pkgPut[<|"note" -> "agent corner, corner-a: quadrature of the A1/A2 corner integrals (definitions of conventions.md) at the listed h; keys as cfL in corner-lib.wl.",
   "hs" -> Append[hs, hOut], "res" -> res|>, cnDir <> "/data/corner-a.m"];
Print["  wrote data/corner-a.m"];
summaryExit[];
