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
(* comb-b.wls T0 -- agent comb, item 4: the POSITION LEMMA.  Rigorous bounds, valid for ALL t >= T0 (T0 >= 8, default 8), on the seven
   critical values ell_j(t) = log u_j(t):
       ell_j = L_j t + a_j + i b_j + 2 pi i (lift) + phi_j(t),   |phi_j - phi_j^(1)| <= E2_j(delta),   |phi_j| <= E1_j(delta),
   with phi^(1) the first corrections of trop (D5) and E1, E2 explicit polynomials in delta = e^{-t} (arms) resp. eps = delta^(1/2) (C).
   INPUTS (item 5, agent local; PROVED there and re-checked here where used): the exact normalised Levi form (loc-levi-normalised.m:
   S_i = grade-0 + R_i(u, 1/Z), sigma_i = S_i(Q, z = 1)); the exact reduction L0 (passive system u = sigma - R(u, 1/Z), node equation
   Lambda/E3 = sigma_3 - Z - R_3(u, 1/Z), arm polynomials); the base contraction L1 (re-checked here at T0).
   ARM CORNERS (exact closed forms, derived here): a double root e of the arm-12 cubic mu^3 - A1 mu^2 + Q1 A2 mu - Q1^2 Q2 Z satisfies
   3 e^2 - 2 A1 e + Q1 A2 = 0, e = A1 (1 -+ s)/3, s = sqrt(1 - 3a), a = Q1 A2/A1^2, and then Z = (A1 - 2e) e^2/(Q1^2 Q2):
     E1^E2 (e = A1(1-s)/3):  Lambda/kappa = -(1/4) F,  kappa = E3/Q2,
         F = [4 A2^2 (1+2s)/(3 A1 (1+s)^2)] [1 - 3 A1 (1+s)^2 Q2 (sigma_3 - R_3)/(A2^2 (1+2s))];
     p1 (e = A1(1+s)/3):     Lambda/kappa = (4/27) F,  kappa = E3/(Q1^2 Q2),
         F = [A1^3 (2s-1)(1+s)^2/4] [1 + 27 Q1^2 Q2 (sigma_3 - R_3)/(A1^3 (2s-1)(1+s)^2)];
     E4^E5, p5: the same with (A1, A2, Q1, Q2) -> (B1, B2, Q5, Q4);   p6: Z = G1^2/(4 Q6), Lambda/kappa = -(1/4) G1^2 [1 - 4 Q6 (sigma_3 - R_3)/G1^2].
   So phi_p = log F EXACTLY, with u = sigma - eps_u, |eps_u| <= M(1/|Z*|), |R_3| <= M_3(1/|Z*|).  EXISTENCE: Phi(Z) = Z_p(u(Z)) maps the disc
   D' = {|Z - Z_p(sigma)| <= rP |Z_p(sigma)|} into itself (u(Z) in the polydisc P, rP bounds the variation of Z_p over P), Brouwer gives a
   fixed point, i.e. a critical value of the family on the wall of the arm root (a root of D(Lambda)); |Z*| >= Gmin delta^-kz.
   log F is computed as a Taylor model in the symbols Q_k (exact rational coefficients; |Q_k| = delta^dd_k) with a remainder bounded by an
   explicit polynomial in delta (nonnegative coefficients, terms above order NORD collapsed with delta <= delta0): valid for all t >= T0.
   C PAIR: lambda_C(w) = 1 + r^2 - r (w + 1/w) + Delta(r w) (item 5 L1(c)); |Delta(Z)| <= DeltaBar(1/|Z|) (recomputed here and compared
   with loc-bounds.m); Cauchy for Delta'; Rouche for the critical points near w = +1 (label 3) and w = -1 (label 1); critical values within
   HC of (1 -+ r)^2.  Counting: seven disjoint discs each containing a root of the degree-7 polynomial D => each contains exactly one.
   NUMERICAL SANITY (not a certificate): the roots of D(Lambda; t) (tracker coefficients e6-coef.m, 80 digits) at t = 10, 15, 20 against
   the bounds.  Controls: a wrong first-order coefficient and a shifted lift violate the bounds numerically.  Writes data/comb-b.m. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr4/comb/comb-lib.wl"];
Print["comb-b.wls  ", DateString[], "  ", $Version];
args = Rest[$ScriptCommandLine];
T0 = If[Length[args] >= 1, ToExpression[args[[1]]], 8];
NORD = 3;
dl0 = expNegUp[T0];                                     (* >= e^{-T0} *)
ep0 = ivSqrtQ[dl0][[2]];                                (* >= e^{-T0/2} *)
chk["T0 = " <> ToString[T0] <> " >= 8 (item 5's base contraction is proved for t >= 8); delta0 = " <> e3[dl0] <> " >= e^{-T0}, eps0 >= sqrt(delta0)",
  T0 >= 8 && dl0 >= Exp[-T0] && ep0^2 >= dl0];
locDir = scrDir <> "/route2/lr5/local";
lvN = Global`pkgGet[locDir <> "/data/loc-levi-normalised.m"]; lbd = Global`pkgGet[locDir <> "/data/loc-bounds.m"];
Rp = lvN["Rpart"]; sigQ = lvN["sigma"];
baseVars = {A1, A2, B1, B2, G1};
(* ---------- majorants of the Levi remainders (item 5, loc-b; recomputed) ---------- *)
termList[p_] := Module[{vars = Join[baseVars, {Zv}, Array[Qv, 6]], e = Expand[p], ts},
   ts = Which[e === 0, {}, Head[e] === Plus, List @@ e, True, {e}];
   Map[Function[tm, Module[{ex = Exponent[tm, #] & /@ vars}, {tm /. Thread[vars -> 1], ex[[1 ;; 5]], ex[[6]], ex[[7 ;; 12]]}]], ts]];
majOf[p_] := Total[(Abs[#[[1]]] dl^(#[[4]] . ddv) (1 + rh)^Total[#[[2]]] YY^(-#[[3]])) & /@ termList[p]];
lipOf[p_] := Total[(Abs[#[[1]]] dl^(#[[4]] . ddv) Total[#[[2]]] (1 + rh)^(Total[#[[2]]] - 1) YY^(-#[[3]])) & /@ termList[p]];
qMajQv[p_] := Total[(Abs[#[[1]]] dl^(#[[4]] . ddv)) & /@ termList[p]];
eqOf = {1, 2, 5, 4, 6};                                  (* A1 <- S1, A2 <- S2, B1 <- S5, B2 <- S4, G1 <- S6 *)
rho0 = 1/100;
Mj = Table[majOf[Rp[[eqOf[[k]]]]] /. rh -> rho0, {k, 5}];
M3 = majOf[Rp[[3]]] /. rh -> rho0;
Sj = Table[qMajQv[sigQ[[eqOf[[k]]]] - 1], {k, 5}];
chk["the passive majorants M_j (rho = 1/100) equal item 5's stored Mmaj exactly", Expand[Mj - lbd["Mmaj"]] === {0, 0, 0, 0, 0}];
chk["the |sigma_j - 1| majorants equal item 5's stored S exactly", Expand[Sj - lbd["S"]] === {0, 0, 0, 0, 0}];

section["base contraction (item 5 L1(a)), re-checked at delta0: |Z| >= eps/4, polydisc |u_j - 1| <= 1/100"];
Module[{Mi = Table[majOf[Rp[[eqOf[[k]]]]], {k, 5}], Li = Table[lipOf[Rp[[eqOf[[k]]]]], {k, 5}], ef, into, lip, minE},
  ef[e_] := Expand[e /. {YY -> 4/ep, dl -> ep^2}];
  minE = Min[Table[Min[Exponent[#, ep, Min] & /@ If[Head[#] === Plus, List @@ #, {#}] &[Expand[ef[x] /. rh -> rho0]]], {x, Join[Mi, Li, Sj]}]];
  into = Table[(ef[Sj[[k]]] + ef[Mi[[k]]]) /. {rh -> rho0, ep -> ep0}, {k, 5}];
  lip = Table[ef[Li[[k]]] /. {rh -> rho0, ep -> ep0}, {k, 5}];
  Print["  min eps-exponent at |Z| = eps/4: ", minE, ";  |sigma - 1| + sup|R| = ", e3 /@ into, ";  Lipschitz ", e3 /@ lip];
  chk["the passive map sends the polydisc into itself and is a contraction (Lip <= 1/2) for |Z| >= eps/4, all t >= T0 (monotone in eps)",
   minE >= 0 && Max[into] <= rho0 && Max[lip] <= 1/2]];

(* ============================== Taylor models in the symbols q[k] ============================== *)
qs = Array[q, 6];
ordEv[ev_] := ev . ddv;
rulesOf[P_] := If[Expand[P] === 0, {}, CoefficientRules[Expand[P], qs]];
majPoly[P_] := Total[(Abs[#[[2]]] dl^ordEv[#[[1]]]) & /@ rulesOf[P]];
truncP[P_] := Module[{r = rulesOf[P]}, {Total[(#[[2]] Times @@ (qs^#[[1]])) & /@ Select[r, ordEv[#[[1]]] <= NORD &]],
    Total[(Abs[#[[2]]] dl^ordEv[#[[1]]]) & /@ Select[r, ordEv[#[[1]]] > NORD &]]}];
collapse[R_] := Module[{e = Expand[R], cr}, If[e === 0, 0, cr = CoefficientRules[e, {dl}];
    Total[If[#[[1, 1]] <= NORD, #[[2]] dl^#[[1, 1]], #[[2]] dl0^(#[[1, 1]] - NORD) dl^NORD] & /@ cr]]];
qtm[P_, R_] := <|"P" -> Expand[P], "R" -> collapse[R]|>;
qConst[c_] := qtm[c, 0];
qFromPoly[P_] := Module[{tp = truncP[P]}, qtm[tp[[1]], tp[[2]]]];
qAdd[x_, y_] := qtm[x["P"] + y["P"], x["R"] + y["R"]];
qSub[x_, y_] := qtm[x["P"] - y["P"], x["R"] + y["R"]];
qScale[x_, c_] := qtm[c x["P"], Abs[c] x["R"]];
qMul[x_, y_] := Module[{tp = truncP[Expand[x["P"] y["P"]]]}, qtm[tp[[1]], majPoly[x["P"]] y["R"] + majPoly[y["P"]] x["R"] + x["R"] y["R"] + tp[[2]]]];
qBound[x_] := Expand[majPoly[x["P"]] + x["R"]];               (* |X| <= qBound(delta) *)
minOrd[pol_] := Module[{e = Expand[pol]}, If[e === 0, Infinity, Exponent[e, dl, Min]]];
c0Of[x_] := x["P"] /. Thread[qs -> 0];
(* power series of Y (constant term 0, min order m >= 1): sum_{k=0}^K c_k Y^k + tail, |tail| <= tf B^(K+1)/(1 - B(delta0)) *)
qSeries[y_, cf_, tf_] := Module[{B = qBound[y], m, K, acc, pw, B0},
   If[c0Of[y] =!= 0, Return[$Failed]];
   m = minOrd[B]; If[m < 1, Return[$Failed]]; K = Ceiling[NORD/m]; B0 = B /. dl -> dl0;
   If[B0 >= 1/2, Return[$Failed]];
   acc = qConst[cf[0]]; pw = qConst[1];
   Do[pw = qMul[pw, y]; acc = qAdd[acc, qScale[pw, cf[k]]], {k, 1, K}];
   qtm[acc["P"], acc["R"] + tf Expand[B^(K + 1)]/(1 - B0)]];
qLog1p[y_] := qSeries[y, If[# == 0, 0, (-1)^(# + 1)/#] &, 1/(Ceiling[NORD/minOrd[qBound[y]]] + 1)];
qInv1p[y_] := qSeries[y, (-1)^# &, 1];
qSqrt1p[y_] := qSeries[y, Binomial[1/2, #] &, 1/2];
qOne = qConst[1];
(* pure-remainder quantity with |X| <= poly(delta) *)
qRem[pol_] := qtm[0, pol];

(* ============================== the arm corners ============================== *)
section["the arm corners: existence (Brouwer), |Z*| bounds, and log F as a Taylor model (order " <> ToString[NORD] <> ", t >= T0)"];
sig = sigQ /. Qv[k_] :> q[k];
sigTM[i_] := qFromPoly[sig[[i]]];     (* the Taylor model of sigma_i at the current order NORD (S_1..S_6; A1 <- 1, A2 <- 2, B1 <- 5, B2 <- 4, G1 <- 6) *)
pdL = 99/100; pdU = 101/100;                             (* |u_j| in [0.99, 1.01] on the polydisc P *)
epsOf[k_, cz_, kz_] := qRem[collapse[Expand[Mj[[k]] /. YY -> cz dl^kz]]];      (* u_k - sigma_k *)
eps3Of[cz_, kz_] := qRem[collapse[Expand[M3 /. YY -> cz dl^kz]]];
sqrtLowQ[x_] := ivSqrtQ[x][[1]];
armData = <||>;
(* E-branch (E1^E2 with arm 12, E4^E5 with arm 45); qa, qb the Q-symbols; kA, kB the passive indices of the arm's (trace, s2) variables *)
doE[name_, qa_, qb_, kA_, kB_, sigA_, sigB_] := Module[{oa = ddv[[qa]], ob = ddv[[qb]], amax, smax, Gmin, cz, kz, rP, uA, uB, e3q, a, s, sm1, logH, num, den, XG, logF},
   amax = dl0^oa pdU/pdL^2; smax = 3 amax/(1 + sqrtLowQ[1 - 3 amax]);
   Gmin = pdL^2 (3 - 2 smax)/(3 pdU (2 + smax)^2); cz = 1/Gmin; kz = ob;
   rP = (1 + 2/99)^3 (1 + 4 smax/(3 - 2 smax)) (1 + 2 smax/(2 - smax))^2 - 1;
   uA = qSub[sigA, epsOf[kA, cz, kz]]; uB = qSub[sigB, epsOf[kB, cz, kz]]; e3q = qSub[sigTM[3], eps3Of[cz, kz]];
   a = qMul[qMul[qConst[q[qa]], uB], qMul[#, #] &[qInv1p[qSub[uA, qOne]]]];
   s = qSqrt1p[qScale[a, -3]]; sm1 = qSub[s, qOne];
   logH = qAdd[qAdd[qScale[qLog1p[qSub[uB, qOne]], 2], qLog1p[qScale[sm1, 2/3]]], qAdd[qScale[qLog1p[qSub[uA, qOne]], -1], qScale[qLog1p[qScale[sm1, 1/2]], -2]]];
   num = qMul[qMul[uA, qMul[#, #] &[qAdd[qOne, s]]], qMul[qConst[q[qb]], e3q]];
   den = qMul[qMul[uB, uB], qAdd[qOne, qScale[s, 2]]];
   XG = qScale[qMul[num, qInv1p[qSub[qScale[den, 1/3], qOne]]], -1];
   logF = qAdd[logH, qLog1p[XG]];
   <|"Gmin" -> Gmin, "cz" -> cz, "kz" -> kz, "rP" -> rP, "smax" -> smax, "logF" -> logF|>];
doP[name_, qa_, qb_, kA_, kB_, sigA_, sigB_] := Module[{oa = ddv[[qa]], ob = ddv[[qb]], amax, smax, Gmin, cz, kz, rP, uA, uB, e3q, a, s, sm1, den, X, logF},
   amax = dl0^oa pdU/pdL^2; smax = 3 amax/(1 + sqrtLowQ[1 - 3 amax]);
   Gmin = pdL^3 (1 - 2 smax) (2 - smax)^2/27; cz = 1/Gmin; kz = 2 oa + ob;
   rP = (1 + 2/99)^3 (1 + 4 smax/(1 - 2 smax)) (1 + 2 smax/(2 - smax))^2 - 1;
   uA = qSub[sigA, epsOf[kA, cz, kz]]; uB = qSub[sigB, epsOf[kB, cz, kz]]; e3q = qSub[sigTM[3], eps3Of[cz, kz]];
   a = qMul[qMul[qConst[q[qa]], uB], qMul[#, #] &[qInv1p[qSub[uA, qOne]]]];
   s = qSqrt1p[qScale[a, -3]]; sm1 = qSub[s, qOne];
   den = qMul[qMul[qMul[uA, uA], uA], qMul[qAdd[qOne, qScale[sm1, 2]], qMul[#, #] &[qAdd[qOne, s]]]];     (* A^3 (2s-1)(1+s)^2 ~ 4 *)
   X = qScale[qMul[qMul[qConst[q[qa]^2 q[qb]], e3q], qInv1p[qSub[qScale[den, 1/4], qOne]]], 27/4];
   logF = qAdd[qAdd[qScale[qLog1p[qSub[uA, qOne]], 3], qLog1p[qScale[sm1, 2]]], qAdd[qScale[qLog1p[qScale[sm1, 1/2]], 2], qLog1p[X]]];
   <|"Gmin" -> Gmin, "cz" -> cz, "kz" -> kz, "rP" -> rP, "smax" -> smax, "logF" -> logF|>];
doP6[] := Module[{Gmin, cz, kz = 4, rP, uG, e3q, X, logF},
   Gmin = pdL^2/4; cz = 1/Gmin; rP = (1 + 2/99)^2 - 1;
   uG = qSub[sigTM[6], epsOf[5, cz, kz]]; e3q = qSub[sigTM[3], eps3Of[cz, kz]];
   X = qScale[qMul[qMul[qConst[q[6]], e3q], qInv1p[qSub[qMul[uG, uG], qOne]]], -4];
   logF = qAdd[qScale[qLog1p[qSub[uG, qOne]], 2], qLog1p[X]];
   <|"Gmin" -> Gmin, "cz" -> cz, "kz" -> kz, "rP" -> rP, "smax" -> 0, "logF" -> logF|>];
nordOf = <|"E1^E2" -> 3, "E4^E5" -> 3, "p1" -> 3, "p5" -> 4, "p6" -> 5|>;   (* order of each Taylor model: first correction + at least one more order *)
armData["E1^E2"] = Block[{NORD = nordOf["E1^E2"]}, doE["E1^E2", 1, 2, 1, 2, sigTM[1], sigTM[2]]];
armData["E4^E5"] = Block[{NORD = nordOf["E4^E5"]}, doE["E4^E5", 5, 4, 3, 4, sigTM[5], sigTM[4]]];
armData["p1"] = Block[{NORD = nordOf["p1"]}, doP["p1", 1, 2, 1, 2, sigTM[1], sigTM[2]]];
armData["p5"] = Block[{NORD = nordOf["p5"]}, doP["p5", 5, 4, 3, 4, sigTM[5], sigTM[4]]];
armData["p6"] = Block[{NORD = nordOf["p6"]}, doP6[]];
cOfArm = <|"E1^E2" -> -q[1]/2 - 2 q[2], "E4^E5" -> -2 q[4] - q[5]/2, "p1" -> -3 q[1]/2, "p5" -> -3 q[5]/2, "p6" -> -2 q[6]|>;
jOfArm = <|"p6" -> 1, "E1^E2" -> 2, "E4^E5" -> 3, "p5" -> 5, "p1" -> 6|>;
armRes = <||>;
Do[Module[{d = armData[p], lf, P, first, o, E1, E2, Rb},
   lf = d["logF"];
   chk[p <> ": every Taylor-model step valid (series arguments of positive order, bounds < 1/2)", AssociationQ[lf] && FreeQ[lf, $Failed]];
   P = lf["P"]; Rb = lf["R"];
   o = Min[ordEv[#[[1]]] & /@ rulesOf[P]];
   first = Total[(#[[2]] Times @@ (qs^#[[1]])) & /@ Select[rulesOf[P], ordEv[#[[1]]] == o &]];
   E1 = qBound[lf]; E2 = Expand[majPoly[P - first] + Rb];
   armRes[p] = <|"first" -> first, "order" -> o, "P" -> P, "R" -> Rb, "E1" -> E1, "E2" -> E2, "Gmin" -> d["Gmin"], "cz" -> d["cz"], "kz" -> d["kz"], "rP" -> d["rP"]|>;
   Print["  ", p, ":  Gmin = ", N[d["Gmin"], 6], " (|Z*| >= Gmin delta^-", d["kz"], "),  rP = ", N[d["rP"], 4], ";  log F = ", P /. q[k_] :> Subscript[Q, k], " + R,  |R| <= ", N[Rb, 5]];
   Print["      first correction ", first /. q[k_] :> Subscript[Q, k], " (order ", o, ");  E1 = ", N[E1, 5], ";  E2 = ", N[E2, 5], "  (min order ", minOrd[E2], ")"];
   chk[p <> ": the first correction is trop's c_p = " <> ToString[cOfArm[p] /. q[k_] :> "Q" <> ToString[k], InputForm], Expand[first - cOfArm[p]] === 0 ||
     (p === "E4^E5" && Expand[first - (-2 q[4])] === 0)];
   chk[p <> ": Brouwer data: rP < 1/2 (Z_p(P) inside D', D' inside |Z| >= Gmin (1 - rP) delta^-kz, far above eps/4)", d["rP"] < 1/2 && d["Gmin"] > 0];
   chk[p <> ": the error after the first correction has order >= order + 1 (E2 = O(delta^" <> ToString[o + 1] <> "))", minOrd[E2] >= o + 1]],
  {p, {"p6", "E1^E2", "E4^E5", "p1", "p5"}}];
(* E4^E5: trop's c includes -Q5/2 (order 3 = the next order); the first (order-2) part is -2 Q4 *)

(* ============================== the C pair ============================== *)
section["the C pair: DeltaBar, Rouche for the critical points, the critical values"];
Module[{S3p, E246, R3ge2, eJ, DB, ef, minE, rw = 1/4, Dp, eta, HC, EC, DBat, dz},
  eJ = Table[Sj[[k]] + Mj[[k]], {k, 5}];
  S3p = qMajQv[sigQ[[3]] - 1 - Qv[3]];
  E246 = (1 + eJ[[2]]) (1 + eJ[[4]]) (1 + eJ[[5]]) - 1;
  R3ge2 = majOf[Rp[[3]] - Qv[3] A2 B2 G1/Zv] /. rh -> rho0;
  DB = S3p + dl E246 YY + R3ge2;
  chk["DeltaBar recomputed from the Levi remainders equals item 5's stored DeltaBar exactly", Expand[DB - lbd["DeltaBar"]] === 0];
  (* DB is a polynomial in dl and YY with nonnegative coefficients: increasing in YY = 1/|Z|; at |Z| = eps c: terms eps^(2a - b) c^-b *)
  ef = Expand[DB /. {dl -> ep^2, YY -> 4/ep}];
  minE = Min[Exponent[#, ep, Min] & /@ If[Head[ef] === Plus, List @@ ef, {ef}]];
  chk["DeltaBar at |Z| = c eps (any c >= 1/4) is a sum of terms eps^k c^-b with k >= 3 (min " <> ToString[minE] <> "): DeltaBar/eps^3 and every bound below are increasing in eps", minE >= 3];
  DBat[zOverEps_] := DB /. {dl -> ep^2, YY -> 1/(ep zOverEps)};           (* DeltaBar at |Z| = eps zOverEps *)
  (* Cauchy on the circle |Z' - Z| = |Z|/2, |Z| = eps |w|, |w| >= 3/4:  |Delta'(Z)| <= DeltaBar(|Z|/2)/(|Z|/2) *)
  Dp = 2 DBat[3/8]/(ep 3/4);
  (* Rouche on |w -+ 1| = 1/4: |1 - w^-2| >= (1/4)(7/4)/(5/4)^2 = 7/25 > |Delta'| *)
  dz = Dp /. ep -> ep0;
  Print["  sup |Delta'| on the Rouche discs (t >= T0): ", e3[dz], "  vs  min |1 - w^-2| = 7/25"];
  chk["Rouche: exactly one critical point of lambda_C(w) in |w - 1| < 1/4 (label 3) and in |w + 1| < 1/4 (label 1), all t >= T0", dz < 7/25];
  (* a posteriori: |w^2 - 1| = |w|^2 |Delta'|  ->  |w -+ 1| <= (5/4)^2 Dp/(7/4) = eta *)
  eta = (25/28) Dp;
  HC = ep eta^2/(1 - eta) + DBat[1 - eta];
  EC = (HC/(1 - ep)^2)/(1 - HC/(1 - ep)^2);
  Print["  eta = ", e3[eta /. ep -> ep0], ",  HC = ", e3[HC /. ep -> ep0], ",  EC = ", e3[EC /. ep -> ep0], "  at t = T0;  EC/eps^3 at T0: ", N[(EC/ep^3) /. ep -> ep0, 5]];
  chk["eta < 1/4 (the refined critical point is inside the Rouche disc) and HC < (1 - eps)^2/2", (eta /. ep -> ep0) < 1/4 && (HC /. ep -> ep0) < (1 - ep0)^2/2];
  cRes = <|"DeltaBar" -> DB, "Dp" -> Dp, "eta" -> eta, "HC" -> HC, "EC" -> EC, "EC3" -> Simplify[(EC/ep^3) /. ep -> ep0]|>];

(* ============================== summary constants ============================== *)
section["the position lemma: constants valid for all t >= T0"];
(* arms: |phi - phi^(1)| <= K2 delta^(o+1), |phi| <= K1 delta^o  (monotone: nonnegative coefficients) *)
Do[Module[{r = armRes[p], o, K1, K2},
   o = r["order"]; K1 = Expand[r["E1"]/dl^o] /. dl -> dl0; K2 = Expand[r["E2"]/dl^(o + 1)] /. dl -> dl0;
   armRes[p] = Join[r, <|"K1" -> K1, "K2" -> K2|>];
   Print["  ", StringPadRight[p, 6], " (label ", labs[[jOfArm[p]]], "):  |phi| <= ", N[K1, 5], " delta^", o, ",   |phi - (", r["first"] /. q[k_] :> "Q" <> ToString[k], ")| <= ", N[K2, 5], " delta^", o + 1]],
  {p, {"p6", "E1^E2", "E4^E5", "p1", "p5"}}];
Print["  C pair (labels 1, 3):  |phi - 2 log(1 -+ r)| <= EC(eps) <= ", N[cRes["EC3"], 5], " eps^3;   |phi| <= -2 log(1 - eps) + EC"];

(* ============================== numerical sanity ============================== *)
section["numerical sanity: the roots of D(Lambda; t) at t = 10, 15, 20 (tracker coefficients, 80 digits; NOT a certificate)"];
Global`pkgGet[scrDir <> "/route2/vtrack/build/vt-arith.wl"]; Global`pkgGet[scrDir <> "/route2/vtrack/build/vt-core.wl"];
coef = Global`pkgGet[scrDir <> "/route2/vtrack/build/data/e6-coef.m"];
VTCore`VTCInit[<|"B" -> coef["B"], "K" -> coef["K"], "deg" -> coef["deg"]|>];
leadEll[j_, t_] := Lv[[j]] t + logVal[avecOf[[j]]] + I Pi bq[[j]];
fullP[j_, t_] := Module[{p = Keys[jOfArm][[Position[Values[jOfArm], j][[1, 1]]]]}, armRes[p]["P"] /. q[k_] :> Qf[k, t]];
numRes = <||>;
Do[Module[{rts = VTCore`VTCRootsNum[t, 80], ells, pred, assign, dlt = Exp[-t], ok = True},
   pred = Table[N[leadEll[j, t] + phi1[j, t], 60], {j, 7}];
   assign = Table[Module[{cands = Table[Module[{l = Log[rt]}, l + 2 Pi I Round[(Im[pred[[j]]] - Im[l])/(2 Pi)]], {rt, rts}]}, First[SortBy[cands, Abs[# - pred[[j]]] &]]], {j, 7}];
   chk["t = " <> ToString[t] <> ": the seven roots of D are matched one-to-one to the seven predicted positions (distinct roots, lifts nearest)",
    Length[Union[Round[N[Re[assign], 30], 10^-25]]] == 7];
   ells = assign;
   Do[Module[{p = Keys[jOfArm][[Position[Values[jOfArm], j][[1, 1]]]], r, res0, res1, res2, b0, b1, b2},
      r = armRes[p];
      res0 = Abs[ells[[j]] - leadEll[j, t]]; res2 = Abs[ells[[j]] - leadEll[j, t] - phi1[j, t]]; res1 = Abs[ells[[j]] - leadEll[j, t] - fullP[j, t]];
      If[p === "E4^E5", res2 = Abs[ells[[j]] - leadEll[j, t] - (-2 Qf[4, t])]];
      b0 = r["E1"] /. dl -> dlt; b2 = r["E2"] /. dl -> dlt; b1 = r["R"] /. dl -> dlt;
      numRes[{t, j}] = <|"res0" -> N[res0, 10], "res1" -> N[res1, 10], "res2" -> N[res2, 10], "E1" -> N[b0, 10], "E2" -> N[b2, 10], "R" -> N[b1, 10]|>;
      Print["  t = ", t, "  ", StringPadRight[labs[[j]], 4], " ", StringPadRight[p, 6], " |phi| = ", e3[res0], " <= E1 ", e3[b0], ";  |phi - phi1| = ", e3[res2], " <= E2 ", e3[b2],
       " (ratio ", N[res2/b2, 3], ");  |phi - P| = ", e3[res1], " <= R ", e3[b1]];
      ok = ok && res0 <= b0 && res2 <= b2 && res1 <= b1], {j, {1, 2, 3, 5, 6}}];
   Do[Module[{res0, res2, bEC = cRes["EC"] /. ep -> Exp[-t/2], rr = rf[t]},
      res2 = Abs[ells[[j]] - leadEll[j, t] - phi1[j, t]]; res0 = Abs[ells[[j]] - leadEll[j, t]];
      numRes[{t, j}] = <|"res0" -> N[res0, 10], "res2" -> N[res2, 10], "EC" -> N[bEC, 10]|>;
      Print["  t = ", t, "  ", StringPadRight[labs[[j]], 4], " C", If[j == 4, "+", "-"], "     |phi| = ", e3[res0], ";  |phi - 2 log(1 -+ r)| = ", e3[res2], " <= EC ", e3[bEC], " (ratio ", N[res2/bEC, 3], ")"];
      ok = ok && res2 <= bEC], {j, {4, 7}}];
   chk["t = " <> ToString[t] <> ": every numerical critical value lies within its rigorous bounds (E1, E2, R, EC)", ok];
   numRes[{t, "ells"}] = N[ells, 50]], {t, {10, 15, 20}}];
Module[{rat = Table[numRes[{t, j}]["res2"]/If[MemberQ[{4, 7}, j], numRes[{t, j}]["EC"], numRes[{t, j}]["E2"]], {t, {10, 15, 20}}, {j, 7}]},
  Print["  ratios |phi - phi1| / bound (rows t = 10, 15, 20; columns 2, 2'', 2', 1, 1', 1'', 3): ", N[rat, 3]];
  chk["the second-order bounds are informative for the labels whose exponentially small margins use them (2'', 2', 1'', 1, 3): ratio >= 1e-3 at t = 20",
   AllTrue[{2, 3, 6, 4, 7}, rat[[3, #]] >= 10^-3 &]]];
(* controls: a wrong first-order coefficient and a shifted lift are caught by the numerical comparison *)
ctrl["E1^E2 with a wrong first correction (-Q1/2 - 2 Q2 + Q1/10) violates the E2 bound at t = 15 and 20",
  AllTrue[{15, 20}, Abs[numRes[{#, "ells"}][[2]] - leadEll[2, #] - phi1[2, #] - Qf[1, #]/10] > (armRes["E1^E2"]["E2"] /. dl -> Exp[-#]) &]];
ctrl["p1 with a wrong first correction (-Q1 in place of -3 Q1/2) violates the E2 bound at t = 10, 15, 20",
  AllTrue[{10, 15, 20}, Abs[numRes[{#, "ells"}][[6]] - leadEll[6, #] + Qf[1, #]] > (armRes["p1"]["E2"] /. dl -> Exp[-#]) &]];
ctrl["the C pair with the correction 2 log(1 + r) exchanged between labels 1 and 3 violates EC at t = 10, 15, 20",
  AllTrue[{10, 15, 20}, Abs[numRes[{#, "ells"}][[4]] - leadEll[4, #] - phi1[7, #]] > (cRes["EC"] /. ep -> Exp[-#/2]) &]];

Global`pkgPut[<|"note" -> "agent comb, comb-b: position lemma. For t >= T0: ell_j = L_j t + a_j + i b_j + phi_j (lift as in comb-lib), arms: |phi - first| <= E2(delta), |phi| <= E1(delta), |phi - P(Q)| <= R(delta) (P the order-NORD Taylor polynomial in the Q_k, q[k] = Q_k); C: |phi - 2 log(1 -+ r)| <= EC(eps). dl = delta, ep = eps = delta^(1/2).",
   "T0" -> T0, "dl0" -> dl0, "ep0" -> ep0, "NORD" -> NORD, "arms" -> armRes, "C" -> cRes, "numerics" -> numRes|>, combDir <> "/data/comb-b-T" <> ToString[T0] <> ".m"];
Print["  wrote data/comb-b-T", T0, ".m"];
summaryExit[];
