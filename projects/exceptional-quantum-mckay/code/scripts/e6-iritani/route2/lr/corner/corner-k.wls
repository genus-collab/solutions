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
(* corner-k.wls -- agent corner, item 2: assemble the deliverable data/corner-K.m (all corner integrals exactly in h, the J-basis translation,
   the start dictionary with the corrected eps_1' = +1), and two summaries:
   K1  exact: the per-label closed-form coefficients (corner-c, corner-b) decompose as  c_{b,p} = B_b(q) + [p = p(b)] q^6 L_out(p)(q) + X_{b,p}(q),
       with W_b = -B_b (omega_C column), c_-(T_b) = q^6 [b = 3]; X nonzero only for (2'', p1) and (2', p5)  (an exact statement about the closed form);
   K2  observed: the scaling of the corner-d differences between t = 10 and t = 20, exponent log(rel10/rel20)/10 against c_p. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr/corner/corner-lib.wl"];
Print["corner-k.wls   ", DateString[]];
cc = Global`pkgGet[cnDir <> "/data/corner-c.m"]["res"]; cb = Global`pkgGet[cnDir <> "/data/corner-b.m"]["res"]["B5"];
labs = {"1", "1'", "1''", "3", "2", "2'", "2''"};
pts = {"E1^E2", "p1", "E4^E5", "p5", "p6"};
own = <|"2''" -> "E1^E2", "1''" -> "p1", "2'" -> "E4^E5", "1'" -> "p5", "2" -> "p6"|>;
Lout = <|"E1^E2" -> q^2 - 1, "E4^E5" -> q^2 - 1, "p6" -> q^2 - 1, "p1" -> q^2 - q^-2, "p5" -> q^2 - q^-2|>;

section["K1  structure of the closed form per label (exact algebra on e6lg-apred2.m, labelling B)"];
base = Association[Table[b -> Expand[cb["cpT"][b] + cb["cmT"][b]], {b, labs}]];     (* B_b := c_+ + c_- = -W_b *)
X = Association[Table[{b, p} -> Expand[cc["perLabel"][b][p] - base[b] - If[own[b] === p, q^6 Lout[p], 0]], {b, labs}, {p, pts}]];
Do[Print["  label ", StringPadRight[b, 4], ": B_b = -W_b = ", InputForm[base[b]], ";  c_-(T_b) = ", InputForm[cb["cmT"][b]],
   ";  own column ", If[KeyExistsQ[own, b], own[b] <> " excess over B_b = " <> ToString[InputForm[Expand[cc["perLabel"][b][own[b]] - base[b]]]], "(none)"],
   ";  other nonzero X: ", Select[Table[{p, X[{b, p}]}, {p, pts}], #[[2]] =!= 0 &]], {b, labs}];
chk["K1: for every label and isolated column, c_{b,p} = B_b + [p = own(b)] q^6 L_out(p) + X_{b,p}, with X = 0 except X(2'',p1) = X(2',p5) = q^8 - q^6",
  AllTrue[Keys[X], If[MemberQ[{{"2''", "p1"}, {"2'", "p5"}}, #], Expand[X[#] - (q^8 - q^6)] === 0, X[#] === 0] &]];
chk["K1: c_-(T_b) = q^6 [b = 3] and B_1 = 1 (label 1 is the vector U: coefficient 1 in every column, K_C+ once)",
  cb["cmT"] === <|"1" -> 0, "1'" -> 0, "1''" -> 0, "3" -> q^6, "2" -> 0, "2'" -> 0, "2''" -> 0|> && base["1"] === 1 &&
   AllTrue[pts, cc["perLabel"]["1"][#] === 1 &]];

section["K2  corner-d: scaling of |G/M - 1| between t = 10 and t = 20 (observed)"];
d10 = Global`pkgGet[cnDir <> "/data/corner-d-t10-2pp2p1pp21p31.m"]["res"]; d20 = Global`pkgGet[cnDir <> "/data/corner-d-t20-2pp2p1pp21p31.m"]["res"];
cOrd = <|"2" -> 4, "2''" -> 1, "2'" -> 2, "1''" -> 1, "1'" -> 3, "3" -> 1, "1" -> 1|>;
scal = Table[Module[{r10 = d10[{b, h}]["rel"], r20 = d20[{b, h}]["rel"]}, {b, h, r10, r20, N[Log[r10/r20]/10, 4], cOrd[b]}], {b, {"2''", "2'", "1''", "2", "1'", "3", "1"}},
   {h, {-1/50 - I, -3/10 + I/5}}];
Do[Print["  label ", StringPadRight[r[[1]], 4], " h = ", StringPadRight[ToString[InputForm[r[[2]]]], 12], ": t = 10 ", sfE[r[[3]]], ",  t = 20 ", sfE[r[[4]]],
   ",  exponent ", r[[5]], "  (model error order c_p = ", r[[6]], ")"], {r, Flatten[scal, 1]}];

section["K3  the deliverable data/corner-K.m"];
hh =.; zz =.; Q =.; x3 =.;
qS = Exp[I Pi hh];
g1 = Gamma[hh] Gamma[-2 hh]/Gamma[-hh]; g2 = Gamma[2 hh] Gamma[-3 hh]/Gamma[-hh];
KCpTerm = ((Pochhammer[-hh, k]/k!)^2) Q^k (x3 + 2 PolyGamma[k + 1] - 2 PolyGamma[k - hh]);
out = <|
   "note" -> "agent corner (Route 2, item 2): the corner integrals of conventions.md (agent trop), EXACT in hh (= h, the exponent), q = Exp[I Pi hh], zz = z = 2/hh. " <>
     "G1 = Gamma[hh] Gamma[-2hh]/Gamma[-hh] (tangent weights (4,-2), (-2,4)); G2 = Gamma[2hh] Gamma[-3hh]/Gamma[-hh] (weights (-4,6)); column factor colF_p = G_p/zz. " <>
     "Local variable lambda = Lambda/kappa_p, kappa_p^hh = Exp[hh kv_p.x] = Exp[(hh/2) lambda_p.x] = J_p/zz exactly (x = <alpha_j, X>, xi included). " <>
     "Every entry was checked by quadrature of its definition (corner-a, corner-b: 1e-30 or better at 4-5 complex hh with Re hh < 0).",
   "A1" -> <|"model" -> "T^2 - T - lambda = 0, 1-form d log(T/(1-T)) = <beta_p, dX'>; corners E1^E2 (2''), E4^E5 (2'), p6 (2); lambda* = -1/4",
     "K" -> (qS^2 - 1) g1, "Kbeta" -> I Pi qS Gamma[1 - 2 hh]/Gamma[1 - hh]^2,
     "Kin" -> (qS^2 + 1) g1, "KinBeta" -> (qS/2) Gamma[hh]^2/Gamma[2 hh],
     "P0[T_L]" -> -2 g1, "P0[T_s]" -> 2 g1,
     "rules" -> "P_n[sheet] = q^(2n) P_0[sheet] (bottom sheets T_L ~ 1 + lambda, T_s ~ -lambda are single-valued at lambda = 0); hairpin around o_n on T_L = P_(n+1) - P_n = -2 q^(2n) K; P_0[T_L] = K - Kin"|>,
   "A2" -> <|"model" -> "T^3 - T^2 + lambda = 0, 1-form d log(T_a/T_b) = <beta_p, dX'>; corners p1 (1''), p5 (1'); lambda* = 4/27",
     "K" -> (qS^2 - qS^-2) g2, "Kbeta" -> -2 I Sin[Pi hh] Gamma[-3 hh] Gamma[1 + hh]/Gamma[1 - 2 hh],
     "Kin" -> (qS^2 + 1 + qS^-2) g2, "KinBeta" -> Gamma[2 hh] Gamma[1 + hh]/Gamma[1 + 3 hh],
     "P0[T_1]" -> -(qS^2 + 1) g2, "P0[T_2]" -> qS^2 g2, "P0[T_3]" -> g2, "P0dlogT" -> "the three entries are FP integrals of lambda^hh d log T_i (i = bottom label) along lambda = -sigma; sum = 0",
     "rules" -> "P_n[T_i] = q^(2n) P_0[s^n T_i] with s swapping T_2 <-> T_3 (bottom labels defined by T_2 ~ +e^(ell/2)); P_0[T_1] - P_0[T_2] = -(K + Kin)"|>,
   "C" -> <|"model" -> "lambda = Lambda/E_3 = (1 - Z)(1 - Q/Z), Q = e^(-x3) exact, r = e^(-x3/2); 1-form d log(Z^2/Q) = <alpha_3, dX'>; K_C- from (1-r)^2 (label 3), K_C+ from (1+r)^2 (label 1), root |Z| > |r|; log Q := -x3; valid for |Q| < 1, 0 < arg r < pi/2 (along d arg r = pi/8)",
     "KCpTerm" -> KCpTerm, "KCp" -> "Sum[KCpTerm, {k, 0, Infinity}]",
     "KCmMinusKCp" -> 2 Pi I Hypergeometric2F1[-hh, -hh, 1, Q],
     "KCpLeading" -> x3 - 2 HarmonicNumber[-1 - hh], "KCmLeading" -> x3 + 2 Pi I - 2 HarmonicNumber[-1 - hh],
     "loop" -> 4 Pi I Hypergeometric2F1[-hh, -hh, 1, Q],
     "P0[Z_X]" -> 2 qS Gamma[-hh] Gamma[1 + hh] Hypergeometric2F1[-hh, -hh, 1, Q],
     "Jbasis" -> "kappa_C^hh K_C-+ = -J_omega + (J_1C/zz) (2 Pi I [C-] - 2 H_{-1-hh}) + O(Q x3): (omega_C, 1_C) entries (W, z A_1C) = (-1, 2 W H_{-1-hh} + Pi R), R = 2 I (C-), 0 (C+)",
     "mainD" -> "Pi I - H_hh - H_{-1-hh} = -2 H_{-1-hh} + 2 Pi I q^2/(q^2 - 1) (= K_C+ constant - P0[Z_X]/(2 F)); main_D's d-entry -2 q^n H_{-1-hh}/z is exactly q^n K_C+"|>,
   "columnRatios" -> <|"K_A1/colF" -> zz (qS^2 - 1), "K_A2/colF" -> zz (qS^2 - qS^-2), "Kin_A1/colF" -> zz (qS^2 + 1), "Kin_A2/colF" -> zz (qS^2 + 1 + qS^-2),
     "P_A1[T_L]/colF" -> -2 zz, "P_A2[T_1..3]/colF" -> zz {-(qS^2 + 1), qS^2, 1}|>,
   "starts" -> <|
     "2''" -> <|"corner" -> "E1^E2", "model" -> "A1", "dir" -> "out", "eps" -> 1, "N" -> 3, "startInJ" -> "q^6 (q^2 - 1) colF J_P1", "L" -> q^6 (q^2 - 1)|>,
     "2'" -> <|"corner" -> "E4^E5", "model" -> "A1", "dir" -> "out", "eps" -> 1, "N" -> 3, "L" -> q^6 (q^2 - 1)|>,
     "2" -> <|"corner" -> "p6", "model" -> "A1", "dir" -> "in", "eps" -> 1, "N" -> 3, "L" -> q^6 (q^2 + 1)|>,
     "1''" -> <|"corner" -> "p1", "model" -> "A2", "dir" -> "out", "eps" -> 1, "N" -> 3, "L" -> q^6 (q^2 - q^-2)|>,
     "1'" -> <|"corner" -> "p5", "model" -> "A2", "dir" -> "in", "eps" -> 1, "N" -> 3, "L" -> q^6 (q^2 + 1 + q^-2),
       "note" -> "eps = +1, NOT the -1 of conventions.md: trop-c's single continuation call jumped to another fibre point (corner-d-diag)"|>,
     "3" -> <|"corner" -> "C-", "dir" -> "out", "eps" -> 1, "N" -> 3, "WR" -> {-q^6, 2 I q^6}|>,
     "1" -> <|"corner" -> "C+", "dir" -> "out", "eps" -> 1, "N" -> 0, "WR" -> {-1, 0}|>|>,
   "closedFormPerLabel" -> <|"isolated" -> cc["perLabel"], "cMinus" -> cb["cmT"], "cPlus" -> cb["cpT"], "base" -> base,
     "note" -> "labelling B of e6lg-apred2.m, T = R(q)^(-1) Pi, units colF_p J_p; c_-+ = coefficients of kappa_C^hh K_C-+"|>|>;
Global`pkgPut[out, cnDir <> "/data/corner-K.m"];
Print["  wrote data/corner-K.m"];
(* re-read and verify two entries against corner-lib *)
back = Global`pkgGet[cnDir <> "/data/corner-K.m"];
chk["K3: the data file re-reads and its A1/A2/C entries equal the closed forms of corner-lib at hh = -1/50 - I, Q = 1/10, x3 = 3",
  Module[{h0 = -1/50 - I}, Abs[N[(back["A1"]["K"] /. hh -> h0) - cfL["KA1"][h0], 30]] < 10^-25 && Abs[N[(back["A2"]["Kin"] /. hh -> h0) - cfL["KA2in"][h0], 30]] < 10^-25 &&
    Abs[Total[Table[N[back["C"]["KCpTerm"] /. {hh -> h0, Q -> 1/10, x3 -> 3, k -> kk}, 50], {kk, 0, 200}]] - KCpSer[h0, N[1/10, 60], 3, 200]] < 10^-25]];
summaryExit[];
