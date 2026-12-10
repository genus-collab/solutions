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
(* loc-b.wls -- agent local, step B: RIGOROUS explicit bounds (exact rational arithmetic on majorant sums; no floating point in any
   inequality that is claimed).
   Notation: delta = e^{-t}, t >= t0 = 8, so delta <= dB := 33547/10^8 (> e^{-8} = 3.35463e-4) and eps = delta^{1/2} <= eB := 1832/10^5.
   Along d, |Q_k| = delta^{dd_k}, dd = (1,1,1,2,3,4).  u = (A1,A2,B1,B2,G1); the passive equations u_i = sigma_i - R_i(u, 1/Z).
   Majorant of a polynomial P = sum c Q^m u^a Z^k (k <= 0) on {|u_j - 1| <= rho} x {|Z| >= 1/Y}:
        maj(P)(rho, Y) = sum |c| delta^{m.dd} (1 + rho)^{|a|} Y^{-k},  and  Lip(P) = sum |c| delta^{m.dd} |a| (1 + rho)^{|a| - 1} Y^{-k}
   (Lip bounds sum_j |dP/du_j| on the same set).  Every majorant is a polynomial with non-negative coefficients in delta, eps, Y, rho,
   hence increasing in each; its value at (dB, eB) bounds it for all t >= 8.
   B1  base contraction on |Z| >= eps/4 (i.e. |w| >= 1/4, w = Z/r): rho = 1/100: maps into and Lip <= 1/2  ->  unique analytic u(Z).
   B2  node 3 at high levels (|lambda_C| >= e^{t/2}): Z = -lambda_C (1 + zeta), the bound q on |log(-Z/lambda_C)|.
   B3  the C region: |Delta(Z)| = |lambda_true(Z) - lambda_model(Z)| <= DeltaBar(|Z|) and |L(Z) - L0| <= LBar(|Z|), |Z| >= eps/4.
   B4  the arm corners: |theta_p| = |log(lamEx_p/lambda_p)| <= Theta_p(y), y = |lambda_p|, on the corner domain (all conditions
       verified for t >= 8 at the worst point of the domain, by monotonicity).
   Output: data/loc-bounds.m (the bound functions as exact expressions in delta, eps, y, Y, and their t = 8 constants). *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr5/local/loc-lib.wl"];
Print["loc-b.wls   ", DateString[]];
lvN = Global`pkgGet[locDir <> "/data/loc-levi-normalised.m"];
Rp = lvN["Rpart"]; sig = lvN["sigma"];
dB = 33547/10^8; eB = 1832/10^5;
chk["constants: dB >= e^{-8} and eB >= sqrt(dB)", dB >= Exp[-8] && eB^2 >= dB];
(* majorants in the symbols dl (delta), rh (rho), YY (1/|Z|) *)
majOf[p_] := Total[(Abs[#[[1]]] dl^(#[[4]] . ddLoc) (1 + rh)^Total[#[[2]]] YY^(-#[[3]])) & /@ termList[p]];
lipOf[p_] := Total[(Abs[#[[1]]] dl^(#[[4]] . ddLoc) Total[#[[2]]] (1 + rh)^(Total[#[[2]]] - 1) YY^(-#[[3]])) & /@ termList[p]];
qMaj[p_] := Total[(Abs[#[[1]]] dl^(#[[4]] . ddLoc)) & /@ termList[p]];      (* for Q-polynomials (no u, Z) *)
(* index map: passive unknown -> equation: A1 <- S_1, A2 <- S_2, B1 <- S_5, B2 <- S_4, G1 <- S_6 *)
eqOf = {1, 2, 5, 4, 6};
Mi = Table[majOf[Rp[[eqOf[[j]]]]], {j, 5}];
Li = Table[lipOf[Rp[[eqOf[[j]]]]], {j, 5}];
Si = Table[qMaj[sig[[eqOf[[j]]]] - 1], {j, 5}];              (* |sigma - 1| *)
Print["  S (|sigma_i - 1|, majorants): ", Si];

section["B1  the passive system: contraction on |u_j - 1| <= 1/100, |Z| >= eps/4"];
rho0 = 1/100;
subsC = {dl -> dB, rh -> rho0, YY -> 4/eB};                 (* |Z| >= eps/4 at the worst eps: Y = 4/eps <= 4/e(t)?  NO: Y = 4/eps grows as eps -> 0 *)
(* Y = 4/eps is DEcreasing in eps: write every Y^n dl^m term as 4^n eps^(2m - n) and require 2m - n >= 0; then monotone in eps. *)
epsForm[e_] := Expand[e /. {YY -> 4/ep, dl -> ep^2}];
minEpsExp[e_] := Module[{ex = Expand[e /. rh -> 0]}, Min[Exponent[#, ep, Min] & /@ If[Head[ex] === Plus, List @@ ex, {ex}]]];
Mieps = epsForm /@ Mi; Lieps = epsForm /@ Li; Sieps = epsForm /@ Si;
Print["  min eps-exponents at |Z| = eps/4: M: ", minEpsExp /@ Mieps, "  Lip: ", minEpsExp /@ Lieps, "  S: ", minEpsExp /@ Sieps];
chk["B1: every majorant term has a non-negative eps-exponent at |Z| = eps/4 (so all are increasing in eps)", Min[minEpsExp /@ Join[Mieps, Lieps, Sieps]] >= 0];
valsIn = Table[(Sieps[[j]] + Mieps[[j]]) /. {ep -> eB, rh -> rho0}, {j, 5}];
valsLip = Table[Lieps[[j]] /. {ep -> eB, rh -> rho0}, {j, 5}];
Print["  |sigma - 1| + sup|R| on the polydisc (t >= 8): ", N[valsIn, 4], "  (must be <= rho = 1/100)"];
Print["  Lipschitz constants: ", N[valsLip, 4], "  (must be <= 1/2)"];
chk["B1: Psi maps the polydisc |u - 1| <= 1/100 into itself for all |Z| >= eps/4, t >= 8", Max[valsIn] <= rho0];
chk["B1: Psi is a contraction (Lipschitz <= 1/2 in the max norm) there", Max[valsLip] <= 1/2];
(* the unique fixed point u(Z): |u_j(Z) - sigma_j| <= M_j(rho0, 1/|Z|), |u_j - 1| <= e_j := S_j + M_j *)
eJ = Table[Si[[j]] + Mi[[j]] /. rh -> rho0, {j, 5}];            (* functions of dl, YY *)
MJ = Table[Mi[[j]] /. rh -> rho0, {j, 5}];

section["B2  node 3 at high levels, |lambda_C| >= e^{t/2}"];
(* on |Z| >= |lambda_C|/2 >= e^{t/2}/2: Y <= 2/eps^(-1)... = 2 e^{-t/2} = 2 eps *)
R3maj = majOf[Rp[[3]]] /. rh -> rho0;
nuHi = 1 + (qMaj[sig[[3]] - 1] /. dl -> ep^2) + (R3maj /. YY -> 2 ep /. dl -> ep^2);           (* |sigma_3 - R_3| on |Z| >= |lambda_C|/2 *)
Print["  nu = sup |sigma_3 - R_3| at high levels <= ", N[nuHi /. ep -> eB, 8], " (t >= 8);  leading ", Normal[Series[nuHi, {ep, 0, 3}]]];
chk["B2: nu <= 1 + 2 delta + ... is <= 1.001 for t >= 8", (nuHi /. ep -> eB) <= 1001/1000];
(* Z = sigma_3 - lambda_C - R_3: |Z + lambda_C| <= nu, |log(-Z/lambda_C)| <= phi(q), q = nu/|lambda_C| *)
phi[x_] := x/(1 - x);

section["B3  the C region: Delta and L"];
(* Delta(Z) = (sigma_3 - 1 - Q3) - Q3 (A2 B2 G1 - 1)/Z - (R_3 - Q3 A2 B2 G1/Z) *)
S3p = qMaj[sig[[3]] - 1 - Qv[3]];
R3ge2 = majOf[Rp[[3]] - Qv[3] A2 B2 G1/Zv] /. rh -> rho0;
E246 = (1 + eJ[[2]]) (1 + eJ[[4]]) (1 + eJ[[5]]) - 1;           (* |A2 B2 G1 - 1| *)
DeltaBar = S3p + dl E246 YY + R3ge2;                            (* function of dl, YY *)
Print["  S3' = |sigma_3 - 1 - Q3| majorant: ", S3p];
Print["  DeltaBar at |Z| = eps/4, eps, 1, and large (t = 8): ", N[{DeltaBar /. {YY -> 4/ep, dl -> ep^2}, DeltaBar /. {YY -> 1/ep, dl -> ep^2}, DeltaBar /. {YY -> 1, dl -> ep^2}, DeltaBar /. {YY -> 0, dl -> ep^2}} /. ep -> eB, 4]];
Print["  leading terms: DeltaBar ~ ", Normal[Series[DeltaBar /. {YY -> 4/ep, dl -> ep^2}, {ep, 0, 4}]], " at |Z| = eps/4;  ~ ", Normal[Series[DeltaBar /. {YY -> 0, dl -> ep^2}, {ep, 0, 5}]], " at |Z| -> oo"];
(* L(Z) = log(A2 B2 G1) + log(1 - b/(a TB)) + log(1 - b'/(a' TB')) + log TL(lamExE) + log TL(lamExE') + log TL(lamEx6)  [exact, loc-a A3/A4]
   bound |L(Z) - L0|, L0 = log(sigma_2 sigma_4 sigma_6), for eps/4 <= |Z| <= Zmax with delta |Z| <= 1/16:
     |log(u_j/sigma_j)| <= phi(M_j/(1 - S_j)) for j = A2, B2, G1;
     |b/a| = |Q1 Q2 Z/(A1 A2)| <= delta^2 |Z|/((1-e1)(1-e2)),  |TB - 1| <= tau (B4),  |log(1 - b/(a TB))| <= phi(|b/a|/(1 - tau));
     |lamExE| <= (|Q2 Z| (1 + e1)/(1 - e2)^2) (1 + tau)^3/(1 - tau - |b/a|)^2 (exact formula lamExE = -(b/a^2) TB^3/(TB - b/a)^2), |log TL(x)| <= phi(tlb(|x|)),
     tlb(x) = 2x/(1 + sqrt(1 - 4x)) >= |TL(x) - 1| for |x| <= 1/4;  similarly for arm 45 (Q4, Q5) and arm 6 (|lamEx6| = |Q6 Z|/|G1|^2). *)
tlb[x_] := 2 x/(1 + Sqrt[1 - 4 x]);
(* e_j with YY -> 1/|Z|; the arm quantities as functions of dl and zz = |Z| *)
eZ = eJ /. YY -> 1/zz; MZ = MJ /. YY -> 1/zz;
{e1, e2, e5, e4, e6} = eZ;
aB = dl (1 + e2)/(1 - e1)^2;                   (* |a| = |Q1 A2/A1^2| *)
apB = dl^3 (1 + e4)/(1 - e5)^2;                (* |a'| = |Q5 B2/B1^2| *)
boaB = dl^2 zz/((1 - e1) (1 - e2));            (* |b/a| *)
bpoapB = dl^5 zz/((1 - e5) (1 - e4));          (* |b'/a'| = |Q5 Q4 Z/(B1 B2)| *)
tauOf[aa_, bb_] := (aa + bb) (10/9)^2;         (* |TB - 1| <= tau if tau <= 1/10 (checked where used): |a|/(1-tau) + |b|/(1-tau)^2 <= (|a|+|b|)(10/9)^2 *)
tauB = tauOf[aB, aB boaB]; taupB = tauOf[apB, apB bpoapB];
lamEB = dl zz (1 + e1)/(1 - e2)^2 (1 + tauB)^3/(1 - tauB - boaB)^2;
lamEpB = dl^2 zz (1 + e5)/(1 - e4)^2 (1 + taupB)^3/(1 - taupB - bpoapB)^2;
lam6B = dl^4 zz/(1 - e6)^2;
LBar = Sum[phi[MZ[[j]]/(1 - (Si[[j]] /. rh -> rho0))], {j, {2, 4, 5}}] + phi[boaB/(1 - tauB)] + phi[bpoapB/(1 - taupB)] +
   phi[tlb[lamEB]] + phi[tlb[lamEpB]] + phi[tlb[lam6B]];
(* validity on eps/4 <= |Z| <= 1/(16 delta): tau <= 1/10, all phi arguments <= 1/2, tlb arguments <= 1/8 *)
Module[{zzMax = 1/(16 dl), vals},
  vals = {tauB, taupB, lamEB, boaB} /. zz -> zzMax /. dl -> dB;
  Print["  at |Z| = 1/(16 delta), t = 8: tau, tau', |lamExE|, |b/a| <= ", N[vals, 4]];
  chk["B3: validity of the L bound on eps/4 <= |Z| <= 1/(16 delta), t >= 8 (tau, tau' <= 1/10, |lamExE| <= 1/8, |b/a| <= 1/8)",
   vals[[1]] <= 1/10 && vals[[2]] <= 1/10 && vals[[3]] <= 1/8 && vals[[4]] <= 1/8]];
Print["  LBar(|Z|) at t = 8 for |Z| = eps/4, eps, 1, 10, 1/(16 delta): ", N[LBar /. {zz -> #} /. dl -> dB & /@ {eB/4, eB, 1, 10, 1/(16 dB)}, 4]];
Print["  LBar at t = 16: ", N[LBar /. {zz -> #} /. dl -> Exp[-16] & /@ {Exp[-8]/4, Exp[-8], 1, 10}, 4]];

section["B4  the arm corners: Theta_p(y), y = |lambda_p|"];
(* high-level base bounds: |Z| >= |lambda_C|/2 >= e^{t/2}/2, Y <= 2 eps *)
eH = eJ /. YY -> 2 ep /. dl -> ep^2; MH = MJ /. YY -> 2 ep /. dl -> ep^2;
{e1H, e2H, e5H, e4H, e6H} = eH;
qOf[lamC_] := nuHi/lamC;        (* q = nu/|lambda_C| *)
(* p6: theta = log(-Z/lambda_C) - 2 log G1;  |lambda_C| = y/delta^4 *)
Th["p6"] = phi[qOf[y/ep^8]] + 2 phi[e6H];
(* E1^E2: theta = log(-Z/lambda_C) + log A1 - 2 log A2 + log TB - 2 log(1 - b/(a TB)),  |lambda_C| = y/delta, |Z| <= |lambda_C| (1 + q) *)
Module[{q = qOf[y/ep^2], a, boa, tau},
  a = ep^2 (1 + e2H)/(1 - e1H)^2; boa = ep^4 (y/ep^2) (1 + q)/((1 - e1H) (1 - e2H)); tau = tauOf[a, a boa];
  Th["E12"] = phi[q] + phi[e1H] + 2 phi[e2H] + phi[tau] + 2 phi[boa/(1 - tau)];
  aux["E12"] = {q, tau, boa}];
(* E4^E5: |lambda_C| = y/delta^2 *)
Module[{q = qOf[y/ep^4], a, boa, tau},
  a = ep^6 (1 + e4H)/(1 - e5H)^2; boa = ep^10 (y/ep^4) (1 + q)/((1 - e5H) (1 - e4H)); tau = tauOf[a, a boa];
  Th["E45"] = phi[q] + phi[e5H] + 2 phi[e4H] + phi[tau] + 2 phi[boa/(1 - tau)];
  aux["E45"] = {q, tau, boa}];
(* p1: 1 + eta = [(-Z/lambda_C)/A1^3 + kc/lambda_p1]/s^3 = [(-Z/lambda_C) + kc A1^3/lambda_p1]/(A1 s)^3, kc = c^2 (1 - 2c);
   |(A1 s)^2 - 1| = |A1^2 - 3 Q1 A2 - 1| <= w1 := delta + 2 (S1' + M1) + (delta + S1' + M1)^2 + 3 delta e2  (S1' = |sigma_1 - 1 - Q1|);
   |c| <= |a|/(2 - 3|a|);  theta = log(1 + X) - (3/2) log((A1 s)^2), |X| <= (1 + q) - 1 + ... :  |X| <= q + |kc| (1 + e1)^3/y  *)
S1p = qMaj[sig[[1]] - 1 - Qv[1]] /. dl -> ep^2;
S5p = qMaj[sig[[5]] - 1 - Qv[5]] /. dl -> ep^2;
Module[{q = qOf[y/ep^6], a, c, kc, w1},
  a = ep^2 (1 + e2H)/(1 - e1H)^2; c = a/(2 - 3 a); kc = c^2 (1 + 2 c);
  w1 = ep^2 + 2 (S1p + MH[[1]]) + (ep^2 + S1p + MH[[1]])^2 + 3 ep^2 e2H;
  Th["p1"] = phi[q + kc (1 + e1H)^3/y] + (3/2) phi[w1];
  aux["p1"] = {q, c, w1}];
(* p5: lambda_p5 = Q4 Q5^2 lambda_C, |lambda_C| = y/delta^8;  a' = Q5 B2/B1^2 *)
Module[{q = qOf[y/ep^16], a, c, kc, w1},
  a = ep^6 (1 + e4H)/(1 - e5H)^2; c = a/(2 - 3 a); kc = c^2 (1 + 2 c);
  w1 = ep^6 + 2 (S5p + MH[[3]]) + (ep^6 + S5p + MH[[3]])^2 + 3 ep^6 e4H;
  Th["p5"] = phi[q + kc (1 + e5H)^3/y] + (3/2) phi[w1];
  aux["p5"] = {q, c, w1}];
(* the Phi bound for A2 corners: Phi = log(1 + c/(s Tt_i)) - log(1 + c/(s Tt_j)),  min|Tt| >= min(1/2, sqrt(2|lamT|/3)),
   |lamT| >= y e^{-|theta|};  |Phi| <= 2 phi(xc), xc = |c|/(|s| m), |s| >= sqrt(1 - 3|a|) *)
PhiB["p1"] = Module[{c = aux["p1"][[2]], a, m}, a = ep^2 (1 + e2H)/(1 - e1H)^2; m = Min[1/2, Sqrt[2 y Exp[-Th["p1"]]/3]]; 2 phi[c/(Sqrt[1 - 3 a] m)]];
PhiB["p5"] = Module[{c = aux["p5"][[2]], a, m}, a = ep^6 (1 + e4H)/(1 - e5H)^2; m = Min[1/2, Sqrt[2 y Exp[-Th["p5"]]/3]]; 2 phi[c/(Sqrt[1 - 3 a] m)]];
(* domains (level offsets s = log y / t) : E12 [-1/2, 1/2] (N_p with halfway splits), E45 [-1/2, 1/2], p1 [-1/2, 1/2], p6 [-1/2, 2], p5 [-2, oo);
   and the extended arm-wise domains: E12 [-1/2, 1 - 2/t] (up to level 40 - 2/t), E45 [-5/2, 3 - 2/t], p1 [-1, oo), p6 [-7/2, oo), p5 [-3, oo) *)
dom = <|"E12" -> {-1/2, 1/2}, "E45" -> {-1/2, 1/2}, "p1" -> {-1/2, 1/2}, "p6" -> {-1/2, 2}, "p5" -> {-2, 4}|>;
lead = <|"E12" -> 1, "E45" -> 2, "p1" -> 1, "p6" -> 4, "p5" -> 3|>;
Do[Module[{f = Th[p] /. y -> Exp[s tt] /. ep -> Exp[-tt/2], vals},
   vals = Table[{s, N[f /. {tt -> 8}, 4], N[f /. {tt -> 16}, 4]}, {s, {dom[p][[1]], 0, dom[p][[2]]}}];
   Print["  Theta_", p, ": at level offsets ", vals[[All, 1]], ": t = 8: ", vals[[All, 2]], ";  t = 16: ", vals[[All, 3]],
    ";  Theta(0)/delta^", lead[p], " at t = 8, 16: ", N[{(f /. s -> 0 /. tt -> 8)/Exp[-8 lead[p]], (f /. s -> 0 /. tt -> 16)/Exp[-16 lead[p]]}, 4]]], {p, {"p6", "E12", "E45", "p1", "p5"}}];
(* validity conditions at the worst points of the domains (t = 8; all conditions are monotone in t at fixed level offset) *)
Module[{ok = True, cond},
  Do[Module[{q, tau, boa, sLo = dom[p][[1]], sHi = dom[p][[2]]},
     q = aux[p][[1]] /. y -> Exp[sLo 8] /. ep -> Exp[-4];
     {tau, boa} = aux[p][[2 ;; 3]] /. y -> Exp[sHi 8] /. ep -> Exp[-4];
     cond = q <= 1/8 && tau <= 1/10 && boa <= 1/8;
     Print["  ", p, ": q(lower edge) = ", N[q, 3], ", tau = ", N[tau, 3], ", |b/a|(upper edge) = ", N[boa, 3]];
     ok = ok && cond], {p, {"E12", "E45"}}];
  Do[Module[{q, c, w1},
     {q, c, w1} = aux[p] /. y -> Exp[dom[p][[1]] 8] /. ep -> Exp[-4];
     Print["  ", p, ": q(lower edge) = ", N[q, 3], ", c = ", N[c, 3], ", w1 = ", N[w1, 3], ", PhiBar at lower edge / corner: ",
      N[{PhiB[p] /. y -> Exp[dom[p][[1]] 8], PhiB[p] /. y -> 4/27} /. ep -> Exp[-4], 3]];
     ok = ok && q <= 1/8 && w1 <= 1/8], {p, {"p1", "p5"}}];
  Module[{q = phi[qOf[Exp[-4]/Exp[-16]]] /. ep -> Exp[-4]}, Print["  p6: q at the lower edge (t = 8) = ", N[q, 3]]; ok = ok && q <= 1/8];
  chk["B4: validity conditions (q <= 1/8, tau <= 1/10, |b/a| <= 1/8, w1 <= 1/8) at the edges of the corner domains, t = 8", ok]];
(* all Theta_p are sums of terms ep^a y^b with a - 2 b s > 0 on the domain: check monotone decrease in t at fixed level offset numerically on a grid *)
Module[{mono = True},
  Do[Module[{f = Th[p] /. y -> Exp[s tt] /. ep -> Exp[-tt/2]},
     Do[mono = mono && (N[(f /. tt -> 8) - (f /. tt -> 9), 30] > 0) && (N[(f /. tt -> 12) - (f /. tt -> 20), 30] > 0), {s, Subdivide[dom[p][[1]], dom[p][[2]], 8]}]], {p, {"p6", "E12", "E45", "p1", "p5"}}];
  chk["B4: Theta_p(e^{s t}) decreases in t (grid of level offsets, t = 8 -> 9 and 12 -> 20)", mono]];

Global`pkgPut[<|"note" -> "agent local, loc-b: rigorous majorant bounds (t >= 8). Symbols: dl = delta = e^-t, ep = delta^(1/2), YY = 1/|Z|, zz = |Z|, y = |lambda_p|.",
   "rho" -> rho0, "Mmaj" -> MJ, "emaj" -> eJ, "S" -> (Si /. rh -> rho0), "nuHi" -> nuHi, "DeltaBar" -> DeltaBar, "LBar" -> LBar,
   "Theta" -> <|"p6" -> Th["p6"], "E12" -> Th["E12"], "E45" -> Th["E45"], "p1" -> Th["p1"], "p5" -> Th["p5"]|>,
   "PhiBar" -> <|"p1" -> PhiB["p1"], "p5" -> PhiB["p5"]|>, "domains" -> dom|>, locDir <> "/data/loc-bounds.m"];
summaryExit[];
