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
(* loc-c.wls -- agent local, step C: the pointwise bounds of loc-b against the EXACT family (arg: t).
   At sample points of each corner domain the exact fibre point is computed by Newton (E6TFibre of e6thimble.wl, the exact E6
   equations Y_i(X') = Y_i(X), i != 3, Y_3(X) - Y_3(X') = Lambda) from the Levi-model start (trop-b's construction, pinned sigma's),
   in the model frame (Z the upper node-3 root, arm roots by decreasing modulus).  From the exact point, INDEPENDENTLY of the bound
   formulas, the Levi data z_j = e^{<omega_j, X' - X>}, the arm roots e, f, g, the base u = (A1, A2, B1, B2, G1), Z are read off, and:
     U   |u_j - sigma_j| against M_j(1/|Z|)                                     (loc-b B1: the passive fixed point)
     TH  theta_p = log(lamEx_p/lambda_p) against Theta_p(|lambda_p|)           (loc-b B4), with lamEx from the ROOTS:
           A1 corners: lamEx = -e2 e3/(e2 + e3)^2 (E1^E2), -f2 f3/(f2 + f3)^2 (E4^E5), -g1 g2/(g1 + g2)^2 (p6);
           A2 corners: lamT = -prod_i (T_i - c)/s^3, T_i = e_i/A1 (p1) or f_i/B1 (p5), c, s from a = Q1 A2/A1^2 (resp. Q5 B2/B1^2);
     PHI (A2) Phi = log(T_1/T_2) - log(Tt_1/Tt_2), Tt = (T - c)/s, against PhiBar(|lambda|);
     W   the integrand d<beta, X'>/d log Lambda = Lambda <beta, dX'/dLambda> (beta = alpha_2, alpha_4, alpha_6, alpha_1, alpha_5) against
         the model d/d log lambda of log(T/(1-T)) (A1) resp. log(T_1/T_2) (A2) at lambda = Lambda/kappa_p on the matching sheet; bound
           A1: 2 m^{-3/2} y (e^Th - 1) + m^{-1/2} (Th(y e) + Th(y/e)),  m = |1 + 4 lambda| - 4 y (e^Th - 1)   (Cauchy radius 1 in log lambda)
           A2: y (e^Th - 1) D2 + (|w(lambda)| + y (e^Th - 1) D2)(Th(y e) + Th(y/e)) + 4 PhiBar(y e^{-1/4}),
               D2 = sum_{i=1,2} 1/((3 mT/4)(3 m3/4)^3), mT = min|T_i|, m3 = min|3T_i - 2| (displacement condition checked);
         only at points with |1 + 4 lambda| >= 1/2 (A1) resp. |log(lambda/(4/27))| >= 1/2 (A2);
     C   (in the Z-chart) Delta(Z) = Lambda/E3 - (1 + Q3 - Z - Q3/Z) against DeltaBar(|Z|); L(Z) - L0 against LBar(|Z|),
         L = log((e1 e2/Q1)(f1 f2/Q5) g1), L0 = log(sigma_2 sigma_4 sigma_6); the Z-chart integrand <alpha_3, dX'/dZ> - 2/Z = -L'(Z) and
         Delta'(Z) against their Cauchy bounds (LBar(|Z|/2) + LBar(3|Z|/2))/(|Z|/2) and DeltaBar(|Z|/2)/(|Z|/2).
   RESOLUTION (run 2, after run 1 showed a vacuous comparison: logs/loc-c-t15-run1-precision.log): every compared quantity carries its
   tracked precision; a sample counts only if that precision is >= 6 digits ("resolved").  A check needs >= 1/2 of its samples resolved.
   STABILITY: every 4th sample is re-solved at 40 more digits; every resolved quantity must agree to relative 1e-3.
   PASS: every resolved ratio actual/bound <= 1.  NON-VACUITY (fixed in advance): per corner, max ratio >= 1/10 for U, TH, PHI, Delta, L
   and >= 1/30 for the integrand checks W, L', Delta'.
   CONTROLS (each must violate the bound at >= 1 resolved sample): (a) the scale kappa_p (1 + delta^{gamma_p - 1/2}) (a model of the
   wrong rate); (b) the neighbouring level's scale; (c) C: the model 1 - Z - Q3/Z (without + Q3); (d) C: L0 -> 0; (e) the integrand
   at the perturbed scale (a). *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/thimble/e6thimble.wl"];
E6TInit[];
Global`pkgGet[Global`pkgSP <> "/route2/lr5/local/loc-lib.wl"];
tt = ToExpression[$ScriptCommandLine[[2]]];
Print["loc-c.wls (run 2)   ", DateString[], "   t = ", tt];
bd = Global`pkgGet[locDir <> "/data/loc-bounds.m"];
lvN = Global`pkgGet[locDir <> "/data/loc-levi-normalised.m"];
Cart = E6TData["Cart"]; fw = E6TData["fw"];
prec0 = Which[tt <= 8, 80, tt <= 10, 90, tt <= 15, 130, True, 160];
dd = {1, 1, 1, 2, 3, 4};
dl0 = Exp[-tt]; ep0 = Exp[-tt/2];
bnum[e_] := N[e /. {dl -> dl0, ep -> ep0}, 40];
kvOf = <|"C" -> {2, 4, 6, 4, 2, 3}, "E12" -> {2, 5, 6, 4, 2, 3}, "E45" -> {2, 4, 6, 5, 2, 3}, "p1" -> {4, 5, 6, 4, 2, 3}, "p6" -> {2, 4, 6, 4, 2, 4}, "p5" -> {2, 4, 6, 5, 4, 3}|>;
gam = <|"E12" -> 1, "E45" -> 2, "p1" -> 1, "p6" -> 4, "p5" -> 3|>;
lamStar = <|"E12" -> -1/4, "E45" -> -1/4, "p6" -> -1/4, "p1" -> 4/27, "p5" -> 4/27|>;
betaIdx = <|"E12" -> 2, "E45" -> 4, "p6" -> 6, "p1" -> 1, "p5" -> 5|>;
neighbour = <|"E12" -> "E45", "E45" -> "E12", "p1" -> "p6", "p6" -> "p1", "p5" -> "p6"|>;
Mfun = bd["Mmaj"];
ThF[p_][yv_] := bnum[bd["Theta"][p] /. y -> yv];
PhF[p_][yv_] := bnum[bd["PhiBar"][p] /. y -> yv];

(* ---------- the context at a working precision ---------- *)
ctxAt[pr_] := ctxAt[pr] = Module[{x, Q, Ev, sigN},
   x = SetPrecision[-2 Pi I E6TData["marks"]/24 + tt dd, pr]; Q = Exp[-x]; Ev = Exp[fw . x];
   sigN = lvN["sigma"] /. Qv[k_] :> Q[[k]];
   <|"p" -> pr, "x" -> x, "Q" -> Q, "Ev" -> Ev, "cd" -> E6TCurveData[tt, dd, pr], "sig" -> sigN,
     "sigU" -> {sigN[[1]], sigN[[2]], sigN[[5]], sigN[[4]], sigN[[6]]}, "kap" -> (N[Exp[# . x], pr] & /@ kvOf)|>];
cubicRoots[s1_, s2_, s3_, pr_] := Module[{T}, T /. Quiet[NSolve[T^3 - s1 T^2 + s2 T - s3 == 0, T, WorkingPrecision -> pr]]];
quadRoots[s1_, s2_] := Module[{d = Sqrt[s1^2 - 4 s2]}, {(s1 + d)/2, (s1 - d)/2}];
bySize[l_] := SortBy[l, -Abs[#] &];
modelPointZ[c_, Z_] := Module[{Q = c["Q"], s = c["sig"], er, fr, gr, z},
   er = bySize[cubicRoots[s[[1]], Q[[1]] s[[2]], Q[[1]]^2 Q[[2]] Z, c["p"]]];
   fr = bySize[cubicRoots[s[[5]], Q[[5]] s[[4]], Q[[5]]^2 Q[[4]] Z, c["p"]]];
   gr = bySize[quadRoots[s[[6]], Q[[6]] Z]];
   z = {er[[1]], er[[1]] er[[2]]/Q[[1]], Z, fr[[1]] fr[[2]]/Q[[5]], fr[[1]], gr[[1]]};
   c["x"] + Cart . Log[z]];
modelPointL[c_, L_] := Module[{s = c["sig"], Q = c["Q"], lc = L/c["Ev"][[3]], Zr},
   Zr = quadRoots[s[[3]] - lc, Q[[3]] s[[2]] s[[4]] s[[6]]]; modelPointZ[c, First[bySize[Zr]]]];
exactAt[c_, L_, x0_] := E6TFibre[c["cd"], SetPrecision[L, c["p"]], SetPrecision[x0, c["p"]], "ItMax" -> 60, "TimeLimit" -> 120, "XBound" -> 5000];
leviOf[c_, xp_] := Module[{Q = c["Q"], z = Exp[fw . (xp - c["x"])], e, f, g, u},
   e = {z[[1]], Q[[1]] z[[2]]/z[[1]], Q[[1]] Q[[2]] z[[3]]/z[[2]]};
   f = {z[[5]], Q[[5]] z[[4]]/z[[5]], Q[[5]] Q[[4]] z[[3]]/z[[4]]};
   g = {z[[6]], Q[[6]] z[[3]]/z[[6]]};
   u = {Total[e], (e[[1]] e[[2]] + e[[1]] e[[3]] + e[[2]] e[[3]])/Q[[1]], Total[f], (f[[1]] f[[2]] + f[[1]] f[[3]] + f[[2]] f[[3]])/Q[[5]], Total[g]};
   <|"e" -> e, "f" -> f, "g" -> g, "u" -> u, "Z" -> z[[3]]|>];
(* a compared value: {actual (abs), bound, tracked precision of the actual} *)
cmp[val_, bound_] := {Abs[val], bound, If[val === 0, Infinity, Precision[val]]};
uRows[c_, lv_] := Module[{Y = 1/Abs[N[lv["Z"], 30]]}, Table[cmp[lv["u"][[j]] - c["sigU"][[j]], bnum[Mfun[[j]] /. YY -> Y]], {j, 5}]];
thetaTrue[c_, p_, lv_, lam_] := Module[{Q = c["Q"], e = lv["e"], f = lv["f"], g = lv["g"], u = lv["u"], a, cc, s, T, lamT},
   Switch[p,
    "E12", Log[(-e[[2]] e[[3]]/(e[[2]] + e[[3]])^2)/lam],
    "E45", Log[(-f[[2]] f[[3]]/(f[[2]] + f[[3]])^2)/lam],
    "p6", Log[(-g[[1]] g[[2]]/(g[[1]] + g[[2]])^2)/lam],
    "p1", a = Q[[1]] u[[2]]/u[[1]]^2; cc = (1 - Sqrt[1 - 3 a])/3; s = Sqrt[1 - 3 a]; T = e/u[[1]]; lamT = -Times @@ (T - cc)/s^3; Log[lamT/lam],
    "p5", a = Q[[5]] u[[4]]/u[[3]]^2; cc = (1 - Sqrt[1 - 3 a])/3; s = Sqrt[1 - 3 a]; T = f/u[[3]]; lamT = -Times @@ (T - cc)/s^3; Log[lamT/lam]]];
phiTrue[c_, p_, lv_] := Module[{Q = c["Q"], u = lv["u"], a, cc, s, T},
   If[p === "p1", a = Q[[1]] u[[2]]/u[[1]]^2; T = lv["e"]/u[[1]], a = Q[[5]] u[[4]]/u[[3]]^2; T = lv["f"]/u[[3]]];
   cc = (1 - Sqrt[1 - 3 a])/3; s = Sqrt[1 - 3 a];
   Log[T[[1]]/T[[2]]] - Log[((T[[1]] - cc)/s)/((T[[2]] - cc)/s)]];
wModelA1[lam_, Ttrue_] := Module[{T = First[SortBy[{1/2 + Sqrt[1/4 + lam], 1/2 - Sqrt[1/4 + lam]}, Abs[# - Ttrue] &]]}, -1/(2 T - 1)];
a2roots[lam_, pr_] := Module[{T}, T /. Quiet[NSolve[T^3 - T^2 + lam == 0, T, WorkingPrecision -> pr]]];
wModelA2[lam_, T1t_, T2t_, pr_] := Module[{rts = a2roots[lam, pr], T1, T2},
   T1 = First[SortBy[rts, Abs[# - T1t] &]]; T2 = First[SortBy[DeleteCases[rts, T1], Abs[# - T2t] &]];
   <|"w" -> (T1 - 1)/(3 T1 - 2) - (T2 - 1)/(3 T2 - 2), "mT" -> Min[Abs[{T1, T2}]], "m3" -> Min[Abs[3 {T1, T2} - 2]]|>];
TtrueOf[p_, lv_] := Switch[p, "E12", lv["e"][[2]]/(lv["e"][[2]] + lv["e"][[3]]), "E45", lv["f"][[2]]/(lv["f"][[2]] + lv["f"][[3]]), "p6", lv["g"][[1]]/(lv["g"][[1]] + lv["g"][[2]]),
   "p1", lv["e"][[1 ;; 2]]/lv["u"][[1]], "p5", lv["f"][[1 ;; 2]]/lv["u"][[3]]];

(* ---------- one arm-corner sample: returns <|key -> cmp or list|> or $Failed ---------- *)
sampleArm[c_, p_, lam_] := Module[{pr = c["p"], kp = c["kap"][p], L, lamN, ex, lv, th, yv = Abs[N[lam, 30]], Th, out = <||>, xg},
   L = kp SetPrecision[lam, pr]; lamN = SetPrecision[lam, pr];
   ex = exactAt[c, L, modelPointL[c, L]];
   If[! TrueQ[ex["ok"]], Return[$Failed]];
   lv = leviOf[c, ex["x"]];
   out["U"] = uRows[c, lv];
   th = thetaTrue[c, p, lv, lamN]; Th = ThF[p][yv];
   out["TH"] = cmp[th, Th];
   xg = N[Exp[-tt (gam[p] - 1/2)], pr];
   out["ctl-a"] = cmp[th + Log[1 + xg], Th];
   out["ctl-b"] = cmp[th - Log[kp/c["kap"][neighbour[p]]], Th];
   If[MemberQ[{"p1", "p5"}, p], out["PHI"] = cmp[phiTrue[c, p, lv], PhF[p][yv]]];
   If[If[MemberQ[{"p1", "p5"}, p], Abs[Log[lamN/(4/27)]] >= 1/2, Abs[1 + 4 lamN] >= 1/2],
    Module[{wT = L ex["v"][[betaIdx[p]]], wM, bw, tr = TtrueOf[p, lv], eth = Exp[Th] - 1, lamP = lamN/(1 + xg), wP},
     If[MemberQ[{"p1", "p5"}, p],
      Module[{mm = wModelA2[lamN, tr[[1]], tr[[2]], pr], D2, disp},
       wM = mm["w"]; D2 = 2/((3 mm["mT"]/4) (3 mm["m3"]/4)^3); disp = yv eth 2/(mm["mT"] mm["m3"]);
       bw = If[disp <= Min[mm["mT"], mm["m3"]/3]/4, N[yv eth D2 + (Abs[wM] + yv eth D2) (ThF[p][yv E] + ThF[p][yv/E]) + 4 PhF[p][yv Exp[-1/4]], 40], Infinity];
       wP = wModelA2[lamP, tr[[1]], tr[[2]], pr]["w"]],
      Module[{m = Abs[1 + 4 lamN] - 4 yv eth},
       wM = wModelA1[lamN, tr];
       bw = If[m > 0, N[2 m^(-3/2) yv eth + m^(-1/2) (ThF[p][yv E] + ThF[p][yv/E]), 40], Infinity];
       wP = wModelA1[lamP, tr]]];
     out["W"] = cmp[wT - wM, bw]; out["ctl-e"] = cmp[wT - wP, bw]]];
   out];

(* ---------- one C sample (in Z) ---------- *)
sampleC[c_, Z0_] := Module[{pr = c["p"], Q = c["Q"], Ev = c["Ev"], sig = c["sig"], Zm, lamM, L, ex, lv, Z, zm, Del, Lz, v, dZdL, Lp, Dp, DB, LB, out = <||>, L0, eps},
   L0 = Log[sig[[2]] sig[[4]] sig[[6]]]; eps = N[Exp[-tt/2], 30];
   Zm = SetPrecision[Z0, pr]; lamM = 1 + Q[[3]] - Zm - Q[[3]]/Zm; L = Ev[[3]] lamM;
   ex = exactAt[c, L, modelPointZ[c, Zm]];
   If[! TrueQ[ex["ok"]], Return[$Failed]];
   lv = leviOf[c, ex["x"]]; Z = lv["Z"]; zm = Abs[N[Z, 30]];
   out["U"] = uRows[c, lv];
   Del = L/Ev[[3]] - (1 + Q[[3]] - Z - Q[[3]]/Z);
   Lz = Log[(lv["e"][[1]] lv["e"][[2]]/Q[[1]]) (lv["f"][[1]] lv["f"][[2]]/Q[[5]]) lv["g"][[1]]] - L0;
   Lz = Lz - 2 Pi I Round[Im[Lz]/(2 Pi)];
   DB = bnum[bd["DeltaBar"] /. YY -> 1/zm]; LB = bnum[bd["LBar"] /. zz -> zm];
   out["Delta"] = cmp[Del, DB]; out["L"] = cmp[Lz, LB];
   out["ctl-c"] = cmp[Del + Q[[3]], DB]; out["ctl-d"] = cmp[Lz + L0, LB];
   v = ex["v"]; dZdL = Z (fw[[3]] . v);
   Lp = 2/Z - v[[3]]/dZdL; Dp = 1/(Ev[[3]] dZdL) - (-1 + Q[[3]]/Z^2);
   If[zm >= eps/2,
    out["Lp"] = cmp[Lp, (bnum[bd["LBar"] /. zz -> zm/2] + bnum[bd["LBar"] /. zz -> 3 zm/2])/(zm/2)];
    out["Dp"] = cmp[Dp, bnum[bd["DeltaBar"] /. YY -> 2/zm]/(zm/2)]];
   out];

(* ---------- the samples ---------- *)
armSamples[p_] := Module[{sLo, sHi, ls = lamStar[p], phis},
   {sLo, sHi} = bd["domains"][p]; phis = {Arg[ls], Arg[ls] + Pi/2, Arg[ls] + Pi};
   Join[Flatten[Table[Exp[s tt + I ph], {s, Subdivide[sLo, sHi, 8]}, {ph, phis}]], Flatten[Table[ls (1 + rr Exp[I ps]), {rr, {1/50, 1/5}}, {ps, {0, Pi/2, Pi}}]]]];
cSamples = Flatten[Table[mo Exp[I ar], {mo, Join[Exp[-tt/2] {1/2, 6/5, 3, 30}, {1/20, 1/2, 3, Exp[tt/4], Exp[tt/2]}]}, {ar, {Pi + Pi/8, Pi/8, Pi/8 + Pi/2}}]];
res = <||>; stab = {};
c0 = ctxAt[prec0]; c1 = ctxAt[prec0 + 40];
T0 = AbsoluteTime[];
Do[Module[{smp = If[p === "C", cSamples, armSamples[p]], rr, nF = 0},
   rr = Table[Module[{o = If[p === "C", sampleC[c0, smp[[i]]], sampleArm[c0, p, smp[[i]]]]},
      If[o === $Failed, nF++];
      (* stability: every 4th sample at 40 more digits *)
      If[o =!= $Failed && Mod[i, 4] == 1,
       Module[{o1 = If[p === "C", sampleC[c1, smp[[i]]], sampleArm[c1, p, smp[[i]]]]},
        If[o1 =!= $Failed,
         Do[If[k === "U",
            Do[If[o[k][[j, 3]] >= 6, AppendTo[stab, {p, k, Abs[o[k][[j, 1]] - o1[k][[j, 1]]]/o[k][[j, 1]]}]], {j, 5}],
            If[o[k][[3]] >= 6, AppendTo[stab, {p, k, Abs[o[k][[1]] - o1[k][[1]]]/o[k][[1]]}]]], {k, Intersection[Keys[o], Keys[o1]]}]]]];
      o], {i, Length[smp]}];
   res[p] = DeleteCases[rr, $Failed];
   Print["  ", p, ": ", Length[res[p]], " exact points, ", nF, " Newton failures   [", Round[AbsoluteTime[] - T0], " s]"]], {p, {"p6", "E12", "E45", "p1", "p5", "C"}}];

(* ---------- verdicts ---------- *)
section["results at t = " <> ToString[tt]];
Do[Module[{keys = Union[Flatten[Keys /@ res[p]]]},
   Do[Module[{vals, resv, rm, nTot, isCtl = StringStartsQ[k, "ctl"], thr},
      vals = If[k === "U", Flatten[Lookup[#, k, Nothing] & /@ res[p], 1], Lookup[#, k, Nothing] & /@ res[p]];
      nTot = Length[vals]; resv = Select[vals, #[[3]] >= 6 &];
      If[isCtl,
       Module[{nv = Count[resv, _?(#[[1]] > #[[2]] &)]},
        ctrl["t = " <> ToString[tt] <> ", " <> k <> " at " <> p <> " violates the bound (" <> ToString[nv] <> " of " <> ToString[Length[resv]] <> " resolved, " <> ToString[nTot] <> " samples)", nv >= 1]],
       rm = If[resv === {}, 0, Max[N[resv[[All, 1]]/resv[[All, 2]], 10]]];
       thr = If[MemberQ[{"W", "Lp", "Dp"}, k], 1/30, 1/10];
       Print["  ", StringPadRight[k <> " " <> p, 10], " resolved ", Length[resv], " of ", nTot, ":  max actual/bound = ", sfE[rm],
        If[resv =!= {}, "   (actual " <> sfE[Min[resv[[All, 1]]]] <> " .. " <> sfE[Max[resv[[All, 1]]]] <> ")", ""]];
       chk["t = " <> ToString[tt] <> ", " <> k <> " " <> p <> ": >= 1/2 of the samples resolved (precision >= 6)", 2 Length[resv] >= nTot];
       chk["t = " <> ToString[tt] <> ", " <> k <> " " <> p <> ": actual <= bound at every resolved sample", rm <= 1];
       chk["t = " <> ToString[tt] <> ", " <> k <> " " <> p <> ": non-vacuous (max ratio >= " <> ToString[thr] <> ")", rm >= thr]]], {k, keys}]], {p, {"p6", "E12", "E45", "p1", "p5", "C"}}];
Print["  stability (re-solve at +40 digits): ", Length[stab], " resolved quantities compared, max relative change ", If[stab === {}, "none", sfE[Max[stab[[All, 3]]]]]];
chk["t = " <> ToString[tt] <> ": every resolved quantity is stable to relative 1e-3 under +40 digits", stab =!= {} && Max[stab[[All, 3]]] <= 10^-3];
Global`pkgPut[<|"t" -> tt, "prec" -> prec0, "res" -> res, "stability" -> stab|>, locDir <> "/data/loc-c-t" <> ToString[tt] <> ".m"];
summaryExit[];
