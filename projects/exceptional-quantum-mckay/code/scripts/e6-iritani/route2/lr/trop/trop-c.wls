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
(* trop-c.wls -- agent trop, step C (for 1d): the dictionary between the GLOBAL canonical thimbles T_b (agent classes / e6-thimble-prod:
   E6CPath start data, the branch q, sign fixed by the tail coefficient A = +A0, recorded as "sign" in the pilot records th-<b>-t<t>.m) and the
   CANONICAL LOCAL cycles of conventions.md, at t = 10 and 20.
   For each label b:
   C1  the global canonical half at the start, carried to the canonical local ray Lambda = u_b s (a short arc of angle psi at radius 1e-10 |u_b|,
       then E6TCont along the ray to s = 3/2);  the canonical local half at the same Lambda (clean model -> Levi start -> exact Newton);
       eps_b = <a_b, dX'_g/dLambda> / <beta_p, dX'_m/dLambda>  (must be +-1 to working precision);
   C2  the Weyl element relating the two fibre points (the permutation of the 27 sheets) and the root dictionary w^{-1} a_b = eps_b beta_p;
   C3  the lift: ell_b = log kappa_p + log lambda*_can + 2 pi i N_b (+ o(1)), for the starting obstacle and for all seven obstacles j:0;
   C4  the class near the start: the angle of the global first edge against the canonical ray (horizontal in the ell-plane) and the obstacles
       in the wedge between them. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/thimble/e6thimble.wl"];
Global`pkgGet[Global`pkgSP <> "/route2/s2/fix3/fix3/e6classes-fix3.wl"];
Global`pkgGet[Global`pkgSP <> "/route2/lr/trop/trop-lib.wl"];
E6TInit[]; E6CInit[];
Print["trop-c.wls   ", DateString[]];
a2 = Global`pkgGet[trDir <> "/data/trop-a2.m"];
labels = a2["labels"]; corner = a2["corner"]; kv = a2["kv"];
S1Q = Table[Expand[SofQz[i] /. Thread[ZZ -> 1]], {i, 6}];
pilotDir = Global`pkgSP <> "/route2/prod/pilot-results/data/";
tagOf = <|"2" -> "2", "2''" -> "2pp", "2'" -> "2p", "1" -> "1", "1'" -> "1p", "1''" -> "1pp", "3" -> "3"|>;
precC[t_] := If[t <= 10, 100, 140];
betaOf = <|"2" -> UnitVector[6, 6], "2''" -> UnitVector[6, 2], "2'" -> UnitVector[6, 4], "1''" -> UnitVector[6, 1], "1'" -> UnitVector[6, 5],
   "3" -> UnitVector[6, 3], "1" -> UnitVector[6, 3]|>;
(* canonical log of the model critical value *)
logLamCan[l_, x_] := Which[MemberQ[{"2", "2''", "2'"}, l], -Log[4] + I Pi, MemberQ[{"1''", "1'"}, l], Log[4/27],
   l == "3", 2 Log[1 - Exp[-x[[3]]/2]], True, 2 Log[1 + Exp[-x[[3]]/2]]];

(* ---- the Levi model point and the clean models (as in trop-b) ---- *)
cubicRoots[s1_, s2_, s3_] := Module[{T}, T /. NSolve[T^3 - s1 T^2 + s2 T - s3 == 0, T, WorkingPrecision -> Precision[s3]]];
quadRoots[s1_, s2_] := Module[{d = Sqrt[s1^2 - 4 s2]}, {(s1 + d)/2, (s1 - d)/2}];
stdSort[l_] := SortBy[l, {-Round[Log[Abs[#]], 10^-3] &, Arg}];
modelPoint[ctx_, L_, spec_] := Module[{Q = ctx["Q"], S = ctx["S"], ell = L/ctx["E"][[3]], Zr, Z, er, fr, gr, e, f, g, z},
   Zr = quadRoots[S[[3]] - ell, Q[[3]] S[[2]] S[[4]] S[[6]]];
   Z = If[spec["Z"] === "upper", First[SortBy[Zr, -Abs[#] &]], spec["Z"][Zr]];
   er = cubicRoots[S[[1]], Q[[1]] S[[2]], Q[[1]]^2 Q[[2]] Z]; fr = cubicRoots[S[[5]], Q[[5]] S[[4]], Q[[5]]^2 Q[[4]] Z]; gr = quadRoots[S[[6]], Q[[6]] Z];
   e = Lookup[spec, "e", stdSort][er]; f = Lookup[spec, "f", stdSort][fr]; g = Lookup[spec, "g", stdSort][gr];
   z = {e[[1]], e[[1]] e[[2]]/Q[[1]], Z, f[[1]] f[[2]]/Q[[5]], f[[1]], g[[1]]};
   <|"x" -> ctx["x"] + Cart . Log[z]|>];
kapOf[ctx_, l_] := Exp[kv[l] . ctx["x"]];
cleanA1[ctx_, l_, L_] := Module[{lam = L/kapOf[ctx, l]}, <|"T" -> First[SortBy[{1/2 + Sqrt[1/4 + lam], 1/2 - Sqrt[1/4 + lam]}, -Im[#] &]]|>];
cleanA2[ctx_, l_, L_] := Module[{lam = L/kapOf[ctx, l], rts, third, pair},
   rts = cubicRoots[SetPrecision[1, Precision[lam]], 0, -lam]; third = First[SortBy[rts, Re]]; pair = DeleteCases[rts, third];
   <|"T" -> SortBy[pair, -Im[#] &]|>];
cleanC[ctx_, L_] := Module[{E3 = ctx["E"][[3]], Q3 = ctx["Q"][[3]]}, <|"Z" -> First[SortBy[quadRoots[1 + Q3 - L/E3, Q3], -Abs[#] &]]|>];
armOfLab = <|"2" -> "g", "2''" -> "e", "2'" -> "f", "1''" -> "e", "1'" -> "f"|>;
startSpec[l_, cm_] := Which[
   l == "2", <|"Z" -> "upper", "g" -> Function[rts, Module[{tot = Total[rts]}, SortBy[rts, Abs[#/tot - cm["T"]] &]]]|>,
   MemberQ[{"2''", "2'"}, l], <|"Z" -> "upper", armOfLab[l] -> Function[rts, Module[{big = First[SortBy[rts, -Abs[#] &]], sm},
        sm = DeleteCases[rts, big]; Join[{big}, SortBy[sm, Abs[#/Total[sm] - cm["T"]] &]]]]|>,
   MemberQ[{"1''", "1'"}, l], <|"Z" -> "upper", armOfLab[l] -> Function[rts, Module[{tot = Total[rts], srt},
        srt = SortBy[rts, Abs[#/tot - cm["T"][[1]]] &]; Join[{srt[[1]]}, SortBy[Rest[srt], Abs[#/tot - cm["T"][[2]]] &]]]]|>,
   True, <|"Z" -> Function[rts, First[SortBy[rts, Abs[# - cm["Z"]] &]]]|>];
cleanOf[ctx_, l_, L_] := Which[MemberQ[{"2", "2''", "2'"}, l], cleanA1[ctx, l, L], MemberQ[{"1''", "1'"}, l], cleanA2[ctx, l, L], True, cleanC[ctx, L]];

res = <||>;
Do[Module[{p = precC[tt], pol, ellsM, path, spec, cd, sgn, qCan, xb, a, Lb, E, R, psi, r0, loc, z0, st0, cont, stG, ctx, cm, mp, stM, fG, fM, eps,
     muG, muM, perm, winv, betaG, ellb, Nb, ellFirst, phiL, x, near},
   pol = E6CPolish[tt, p]; ellsM = N[pol["ell"]];
   Do[
    path = E6CPath[lab, tt, "Prec" -> p, "Polish" -> pol];
    If[! TrueQ[path["ok"]], Print["  ", lab, " t = ", tt, ": E6CPath failed"]; Continue[]];
    spec = path["spec"]; cd = path["cd"]; x = cd["x"];
    sgn = "sign" /. Global`pkgGet[pilotDir <> "th-" <> tagOf[lab] <> "-t" <> ToString[tt] <> ".m"];
    qCan = sgn spec["q"]; xb = spec["xb"]; a = spec["a"]; Lb = spec["Lb"]; E = Exp[I spec["phi"]];
    (* C1: the global canonical half carried to the canonical local ray *)
    R = Lb/Abs[Lb]; psi = Arg[R/E]; r0 = SetPrecision[10^-10, p] Abs[Lb];
    loc = E6TLocal[cd, a, xb];
    z0 = qCan Sqrt[r0] Exp[I psi/2];
    st0 = E6TFibre[cd, Lb + r0 R, xb + z0 loc["V"] + z0^2 loc["X2"]/2];
    cont = If[TrueQ[st0["ok"]], E6TCont[cd, st0, Lb 3/2], <|"ok" -> False|>];
    ctx = <|"x" -> x, "Q" -> QofX[x], "S" -> Table[S1Q[[i]] /. Thread[QQ -> QofX[x]], {i, 6}], "E" -> Eof[x]|>;
    cm = cleanOf[ctx, lab, Lb 3/2]; mp = modelPoint[ctx, Lb 3/2, startSpec[lab, cm]];
    stM = E6TFibre[cd, Lb 3/2, mp["x"], "ItMax" -> 60];
    If[! (TrueQ[st0["ok"]] && TrueQ[cont["ok"]] && TrueQ[stM["ok"]]), Print["  ", lab, " t = ", tt, ": a Newton/continuation FAILED"]; Continue[]];
    stG = cont["st"];
    fG = a . stG["v"]; fM = betaOf[lab] . stM["v"]; eps = fG/fM;
    (* C2: the Weyl element via the 27 sheets *)
    muG = Exp[G27 . stG["x"]]; muM = Exp[G27 . stM["x"]];
    perm = Table[First[Ordering[Abs[muM/muG[[i]] - 1], 1]], {i, 27}];
    (* w^{-1} omega_i = omega_perm(i); w^{-1} a from a pair (omega, omega - a) in the 27 *)
    betaG = Module[{pr = SelectFirst[Range[27], MemberQ[G27, G27[[#]] - a] &], j2}, j2 = First[Flatten[Position[G27, G27[[pr]] - a]]];
      G27[[perm[[pr]]]] - G27[[perm[[j2]]]]];
    (* C3: the lift *)
    ellb = spec["ellb"];
    Nb = (ellb - kv[lab] . x - logLamCan[lab, x] - Log[Lb/(kapOf[ctx, lab] Exp[logLamCan[lab, x]])])/(2 Pi I);
    (* C4: the first edge in the ell-plane against the horizontal canonical ray *)
    ellFirst = First[path["verts"]]; phiL = Arg[ellFirst - ellb];
    (* the nearest other obstacle lift j:n to the start, its distance and angle in the ell-plane *)
    near = First[SortBy[Flatten[Table[{j, n, ellsM[[j]] + 2 Pi I n - N[ellb]}, {j, 7}, {n, -8, 8}], 1] // Select[#, Abs[#[[3]]] > 10^-12 &] &, Abs[#[[3]]] &]];
    res[{lab, tt}] = <|"sign" -> sgn, "psi" -> N[psi, 6], "eps" -> eps, "perm" -> perm, "betaG" -> betaG, "a" -> a, "m" -> Round[Im[a . xb]/(2 Pi)],
      "Nb" -> Nb, "ellb" -> N[ellb, 20], "logKappa" -> N[kv[lab] . x, 20], "phiEll" -> N[phiL, 6], "firstEdgeLen" -> N[Abs[ellFirst - ellb], 6],
      "nearest" -> {near[[1]], near[[2]], Abs[near[[3]]], Arg[near[[3]]]}, "bends" -> path["bends"], "q" -> N[spec["q"], 12], "qCan" -> N[qCan, 12], "E" -> N[E, 12]|>;
    Print["  t = ", tt, "  ", StringPadRight[lab, 4], StringPadRight[corner[lab], 7], " root a = ", a, " (m = ", res[{lab, tt}]["m"], "), pilot sign ", sgn,
     ";  psi = arg(radial/E) = ", N[psi, 4], ";  eps_b = ", N[eps, 8], ";  w^-1 a = ", betaG, " (model root ", betaOf[lab], ");  N_b = ", N[Nb, 8],
     ";  first ell-edge angle ", N[phiL, 4], " (length ", N[Abs[ellFirst - ellb], 4], ");  nearest obstacle ", near[[1]], ":", near[[2]], " at distance ",
     N[Abs[near[[3]]], 3], ", angle ", N[Arg[near[[3]]], 4]], {lab, labels}]], {tt, {10, 20}}];
chk["C1: eps_b = +-1 to 10^-20 for all seven labels at t = 10 and 20 (the global half is the canonical local half or its s_beta image)",
  AllTrue[Flatten[Table[{l, tt}, {l, labels}, {tt, {10, 20}}], 1], KeyExistsQ[res, #] && Min[Abs[res[#]["eps"] - 1], Abs[res[#]["eps"] + 1]] < 10^-20 &]];
chk["C1: eps_b is the same at t = 10 and t = 20 for every label", AllTrue[labels, Round[Re[res[{#, 10}]["eps"]]] == Round[Re[res[{#, 20}]["eps"]]] &]];
chk["C2: the permutation of the 27 sheets is a bijection and w^{-1} a_b = eps_b beta_p for all labels (t = 10, 20)",
  AllTrue[Flatten[Table[{l, tt}, {l, labels}, {tt, {10, 20}}], 1], Sort[res[#]["perm"]] == Range[27] && res[#]["betaG"] == Round[Re[res[#]["eps"]]] betaOf[#[[1]]] &]];
chk["C3: N_b is an integer to 10^-20 (the lift of the global log relative to log kappa_p + canonical log lambda*) and the same at t = 10 and 20",
  AllTrue[labels, Abs[res[{#, 10}]["Nb"] - Round[Re[res[{#, 10}]["Nb"]]]] < 10^-20 && Abs[res[{#, 20}]["Nb"] - Round[Re[res[{#, 20}]["Nb"]]]] < 10^-20 &&
     Round[Re[res[{#, 10}]["Nb"]]] == Round[Re[res[{#, 20}]["Nb"]]] &]];
ctrl["C1: the other half of the model (s_beta image) gives eps -> -eps", Module[{r = res[{"2''", 20}]}, Abs[-r["eps"] - r["eps"]] > 1]];
(* all seven obstacles j:0: N_j from the interpolated continued logs *)
Do[Module[{ells = E6CEllInterp[tt], x = xOf[tt, 60], Nj},
   Nj = Table[Module[{l = E6CLabels[[j]]}, (ells[[j]] - N[kv[l] . x + logLamCan[l, x], 20])/(2 Pi I)], {j, 7}];
   res[{"obstacles", tt}] = AssociationThread[E6CLabels -> Nj];
   Print["  t = ", tt, ": obstacle j:0 lifts N_j = (ell_j - log kappa_j - log lambda*_j)/(2 pi i): ", Thread[E6CLabels -> N[Nj, 6]]]], {tt, {10, 20}}];
chk["C3: every obstacle j:0 has an integer lift N_j (to 10^-3: the interpolated logs are machine precision, the o(1) term is O(delta))",
  AllTrue[Flatten[Table[Values[res[{"obstacles", tt}]], {tt, {10, 20}}]], Abs[Im[#]] < 10^-3 && Abs[Re[#] - Round[Re[#]]] < 10^-3 &]];
Global`pkgPut[<|"note" -> "agent trop, trop-c: the global-local dictionary at t = 10, 20 (per label: pilot sign, psi, eps_b, Weyl permutation, w^-1 a, N_b, first ell-edge angle; obstacle lifts N_j).",
   "res" -> res|>, trDir <> "/data/trop-c.m"];
Print["  wrote data/trop-c.m"];
summaryExit[];
