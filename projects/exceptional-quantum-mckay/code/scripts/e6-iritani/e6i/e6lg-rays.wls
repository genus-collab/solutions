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
Global`pkgDepth = 1;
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
(* e6lg-rays.wls : Part B of the E6 integral-structure computation -- the orbifold-point Jacobian of the twelve ray periods.
   The rays R_k = {mu = e^{i pi k/6} e^u, u real}, k = 0..11, on the sheet Lambda_B = mu^6 + mu^-6 of the E6 curve (tau = 0), continued to
   tau != 0 as the nearby root of p_a Lambda^2 + p_b Lambda + p_c = 0. For even k the ray meets a special point of the tau = 0 curve at u = 0
   (a tacnode of the two sheets for k = 2, 6, 10; a triple vertical line mu^3 = 1 for k = 0, 4, 8) and is DETOURED along the semicircle
   u = delta e^{i phi}, phi from pi to 0 (Im u > 0), a fixed path avoiding the moving singularities (branch points within O(tau^{1/2}) resp.
   O(tau^{1/3}) of the point, the pole of Lambda on the line at mu^3 = 1 exactly, for every tau).
   Branch convention: on R_k, Lambda^h := e^{i pi h k} ((-1)^k Lambda)^h with the principal power of (-1)^k Lambda ~ 2 cosh 6u > 0 (tau = 0).
   Period: Pi_k(tau) := int_{R_k} Lambda^h dmu/mu = int Lambda(e^{i pi k/6} e^u; tau)^h du,  h = 2 nu/z, Re h < 0.
   CLOSED FORMS at tau = 0 (S1), with G(s', b) := int (2 cosh sigma)^{-s'} e^{b sigma} dsigma = Gamma((s'+b)/2) Gamma((s'-b)/2)/(2 Gamma(s')):
     Pi_k(0) = e^{i pi h k} (1/6) G(-h, 0),
     d_{tau_c} Pi_k(0) = h e^{i pi (h-1) k} sum_n a_{c,n} e^{i pi n k/6} (1/6) G(1-h, n/6)      (iota_B[c] = sum_n a_{c,n} mu^n),
   the Beta integrals with |n|/6 = 1 - 2 f_1(c), i.e. the Gamma-class factors Gamma(rho+f1)Gamma(rho+f2), rho = -h/2, of prop:E6master.
   The 1-jet in the ORBIFOLD flat coordinates x (tau = M x): B_{k,0} = Pi_k(0)/z, B_{k,g} = d_{x_g} Pi_k(0) = sum_c M_{cg} d_{tau_c} Pi_k(0).
   S1  closed forms for all twelve rays; the master identity on the six clean rays (read-offs w^(2), w^(2'), w^(2'')); the seven-ray basis:
       the rows are distinct characters of Z_12 in the seven columns, det B != 0 for the chosen subset (the best-conditioned of the 792).
   S2  numerics: Pi_k(0) for all twelve rays (the detoured ones included) against the closed forms; for the chosen seven rays the central
       differences in the six tau-directions against d_{tau_c} Pi_k(0), real and imaginary steps; the detour is invisible at first order
       (control: the two detours differ in value at tau != 0).
   Writes data/e6lg-rays.m: the closed-form B (as expressions in h, z and the exact data), the chosen rays, the numerical B at (nu, z).
   Arguments: [nu] [z] [ray list for the numerics]; defaults nu = 1, z = -10/7 + 1/7 I (Re h < 0), the chosen seven. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sf[x_] := ToString[N[x, 4], InputForm];
spDir = Global`pkgSP <> "/e6i";
dataDir = spDir <> "/data"; proj = Global`pkgProj; E6DIR = proj <> "/scripts/data/e6";
args = Rest[$ScriptCommandLine];
nuV = If[Length[args] >= 1, ToExpression[args[[1]]], 1]; zV = If[Length[args] >= 2, ToExpression[args[[2]]], -10/7 + I/7];
hV = 2 nuV/zV;
Print["e6lg-rays.wls   ", DateString[], "   nu = ", nuV, ", z = ", zV, ", h = 2 nu/z = ", N[hV, 6]];
If[Re[hV] >= 0, Print["FAIL  Re h must be negative"]; Exit[1]];
data = Global`pkgGet[E6DIR <> "/e6-group-data.m"]; op = Global`pkgGet[dataDir <> "/e6lg-op.m"];
{Cart, marks, M, Minv, chi, clSize, dims, irrNames} = {"Cart", "marks", "Mmat", "Minv", "chi", "clSize", "dims", "irrNames"} /. data;
{iotaB, wch, fage, q1c} = {"iotaB", "wch", "fage", "q1c"} /. op;
cyc = w^8 - w^4 + 1; wN = Exp[2 Pi I/24]; toC[e_] := Expand[e /. w -> wN];
secN = {"[-1]", "[4]", "[3]", "[3']", "[6]", "[6']"};
refl[i_][v_] := v - (Cart . v)[[i]] UnitVector[6, i];
orbit[v0_] := FixedPoint[Union[#, Flatten[Table[refl[i] /@ #, {i, 6}], 1]] &, {v0}];
fw = Inverse[Cart]; orbs = orbit /@ fw; G1 = orbs[[1]];
Ys = {Y1, Y2, Y3, Y4, Y5, Y6}; Q1sym = Sum[q1c[[k + 1]] mu^k, {k, 0, 21}];

(* ============================== S1 ============================== *)
section["S1  the closed forms of the 1-jets of the twelve rays"];
Gf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
P0[k_, h_] := Exp[I Pi h k] Gf[-h, 0]/6;
dPi[k_, c_, h_] := h Exp[I Pi (h - 1) k] Sum[toC[t[[2]]] Exp[I Pi t[[1]] k/6] Gf[1 - h, t[[1]]/6], {t, iotaB[[c]]}]/6;
MN = N[toC[M], 40];                                                            (* tau = M x: tau_c = sum_g M_{cg} x_g *)
Bcf[k_, h_, z_] := Join[{P0[k, h]/z}, Table[Sum[MN[[c, g]] dPi[k, c, h], {c, 6}], {g, 6}]];
(* the master identity on the clean rays: (2/h) d_{tau_c} log Pi = w_c Gamma(rho+f1)Gamma(rho+f2)/(rho Gamma(rho)^2), rho = -h/2 *)
wchN = N[toC[wch], 30]; rhoV = -hV/2;
gam[c_] := Gamma[rhoV + fage[[c]]] Gamma[rhoV + 1 - fage[[c]]]/(rhoV Gamma[rhoV]^2);
readoff = Table[(2/hV) dPi[k, c, hV]/P0[k, hV]/gam[c], {k, 0, 11}, {c, 6}];
Do[Print["  ray k = ", k, ": (2/h) d_c log Pi / (Delta_0/Delta_c) = ", Chop[N[readoff[[k + 1]], 6], 10^-12]], {k, 0, 11}];
match[v_] := Select[Range[7], Max[Abs[wchN[[#]] - v]] < 10^-20 &];
chk["the clean rays read off the central characters: 2 at k = 3, 9; 2' at k = 1, 7; 2'' at k = 5, 11 (prop:E6master at the six clean points)",
  Table[irrNames[[match[readoff[[k + 1]]]]], {k, {3, 9, 1, 7, 5, 11}}] === {{"2"}, {"2"}, {"2'"}, {"2'"}, {"2''"}, {"2''"}}];
chk["the even rays read off no central character (their special points are tacnodes and line points)", And @@ Table[match[readoff[[k + 1]]] === {}, {k, 0, 10, 2}]];
ctrl["the read-off at k = 3 is not w^(2') (the wrong branch fails)", Max[Abs[wchN[[5]] - readoff[[4]]]] > 1/10];
(* the rows as characters of Z_12: row k = e^{i pi h k} (a, (-1)^k b_c e^{i pi n k/6}): the seven columns carry distinct characters *)
chk["the twelve rows of the 1-jet (tau-coordinates) satisfy the character rule: entry(k)/entry(0) = e^{i pi h k} (-1)^k e^{i pi n k/6} for the monomial insertions, and e^{i pi h k} for the identity column",
  And @@ Flatten[Table[{Abs[P0[k, hV]/P0[0, hV] - Exp[I Pi hV k]] < 10^-25,
     Table[If[Length[iotaB[[c]]] == 1, Abs[dPi[k, c, hV]/dPi[0, c, hV] - Exp[I Pi (hV - 1) k] Exp[I Pi iotaB[[c, 1, 1]] k/6]] < 10^-25, True], {c, 6}]}, {k, 0, 11}]]];
(* THE RANK STRUCTURE. Rows k and k+6: the identity and the even-n columns scale by e^{6 i pi h}, the [4] column (n = +-3) by -e^{6 i pi h}; the [4]
   column vanishes on odd k (cos(pi k/2) = 0), so on the clean rays row(k+6) is proportional to row(k). On rays of one parity the columns
   [3] (n = -2) and [6'] (n = 4), and [3'] (n = 2) and [6] (n = -4), coincide as functions of the ray (e^{-2 i pi m/3} = e^{4 i pi m/3}, m = k/2).
   Hence the six clean rays span 3 dimensions, the six special rays 4, and all twelve span 7: a basis takes three clean rays from distinct
   classes modulo 6 and four special rays, e.g. the consecutive rays k = 0..6 (default). *)
Bfull = Table[Bcf[k, hV, zV], {k, 0, 11}];
rankOf[rows_] := MatrixRank[N[Bfull[[rows + 1]], 30], Tolerance -> 10^-20];
svRatio[rows_] := Module[{sv = SingularValueList[N[Bfull[[rows + 1]], 30], Tolerance -> 0]}, Last[sv]/First[sv]];
Print["  rank of the 1-jet matrix on all twelve rays: ", rankOf[Range[0, 11]], ";  on the six clean rays (odd k): ", rankOf[Range[1, 11, 2]], ";  on the six special rays (even k): ", rankOf[Range[0, 10, 2]]];
chk["the twelve rows span 7 dimensions, the six clean rays 3 and the six special rays 4 (the rank structure above)",
  rankOf[Range[0, 11]] == 7 && rankOf[Range[1, 11, 2]] == 3 && rankOf[Range[0, 10, 2]] == 4];
ctrl["rays k and k+6 are proportional on the clean rays (rows 1 and 7 have rank 1) and independent on the special rays (rows 0 and 6 have rank 2)", rankOf[{1, 7}] == 1 && rankOf[{0, 6}] == 2];
subsets = Subsets[Range[0, 11], {7}];
fullRank = Select[subsets, rankOf[#] == 7 &];
Print["  seven-ray subsets of full rank: ", Length[fullRank], " of ", Length[subsets], ";  the best-conditioned (smallest/largest singular value): ",
  Take[Reverse[SortBy[fullRank, svRatio]], 3] /. s_List /; VectorQ[s, IntegerQ] :> {s, sf[svRatio[s]]}];
chosen = If[Length[args] >= 3 && StringTrim[args[[3]]] =!= "", ToExpression[args[[3]]], Range[0, 6]];
Print["  chosen rays: ", chosen, ";  rank ", rankOf[chosen], ", |det B| = ", sf[Abs[Det[Bfull[[chosen + 1]]]]], ", smallest/largest singular value ", sf[svRatio[chosen]]];
chk["the chosen seven rays give an invertible B (rank 7, smallest/largest singular value > 1e-6)", rankOf[chosen] == 7 && svRatio[chosen] > 10^-6];
ctrl["a subset with two clean rays of the same class modulo 6 (k = 1, 7) is NOT a basis", rankOf[{1, 7, 3, 0, 2, 4, 6}] < 7];

(* ============================== S2 ============================== *)
section["S2  the periods numerically"];
prec = 80; wp = 30; hp = 70; Umax = 12; delta = 1/20; eps = 10^-7;
MinvN = N[Minv /. w -> wN, 80];
expW[c_, tau_] := N[wN^(-(c . marks)) Exp[(Cart . c) . (MinvN . tau)], prec];
coeffs[tau_] := coeffs[tau] = Module[{a, YN},
   a = expW[#, tau] & /@ G1; YN = Table[Total[expW[#, tau] & /@ orbs[[i]]], {i, 6}];
   {CoefficientList[Expand[mu^3 Q1sym /. Thread[Ys -> YN]], mu], CoefficientList[Expand[Times @@ (a - mu)], mu]}];
poly[cl_, m_] := Fold[#1 m + #2 &, 0, Reverse[cl]];
pa[m_] := m^9 (m^3 - 1)^3;
rootNear[cl_, m_, ref_] := Module[{A = pa[m], B = poly[cl[[1]], m], C0 = poly[cl[[2]], m], sq, q, r2, r1},
   sq = Sqrt[B^2 - 4 A C0]; q = If[Abs[B + sq] >= Abs[B - sq], -(B + sq)/2, -(B - sq)/2]; r2 = C0/q;
   If[A == 0, r2, r1 = q/A; If[Abs[r1 - ref] < Abs[r2 - ref], r1, r2]]];
lamB[m_] := m^6 + m^-6;
(* the integrand on ray k: Lambda^h with the branch e^{i pi h k} ((-1)^k Lambda)^h, the logarithm of (-1)^k Lambda_B = 2 cosh 6u continued along the
   detour: on the arc of radius dl above (side = +1) or below (side = -1) u = 0 it winds once around 0 when 6 dl > pi/2 (the arc then encloses
   the zero of Lambda_B at u = side i pi/12), and the right straight part carries the factor e^{-side 2 pi i h} *)
lg0[u_, side_, dl_] := If[Re[u] <= 0, -6 u + Log[1 + Exp[12 u]], 6 u + Log[1 + Exp[-12 u]] - side 2 Pi I Boole[Cos[6 dl] < 0]];
integrand[k_, tau_, h_, cl_, zero_, side_, dl_][u_?NumericQ] := Module[{uu = SetPrecision[u, hp], m, L},
   m = SetPrecision[Exp[I Pi k/6], hp] Exp[uu]; L = If[zero, lamB[m], rootNear[cl, m, lamB[m]]];
   N[Exp[I Pi h k] Exp[h (lg0[uu, side, dl] + Log[(-1)^k L/(2 Cosh[6 uu])])], wp + 10]];
PiRay[k_, tau_, h_, side_: 1, dl_: delta] := Module[{cl = coeffs[tau], zero = (Max[Abs[tau]] == 0), f, opts},
   f = integrand[k, tau, h, cl, zero, side, dl];
   opts = {WorkingPrecision -> wp, PrecisionGoal -> 24, AccuracyGoal -> 40, MaxRecursion -> 30};
   If[EvenQ[k],
    NIntegrate[f[u], {u, -Umax, -dl}, Evaluate[Sequence @@ opts]] + NIntegrate[f[u], {u, dl, Umax}, Evaluate[Sequence @@ opts]]
     + NIntegrate[f[dl Exp[I side phi]] I side dl Exp[I side phi], {phi, Pi, 0}, Evaluate[Sequence @@ opts]],    (* side = +1: Im u > 0; dl = the detour radius *)
    NIntegrate[f[u], {u, -Umax, 0, Umax}, Evaluate[Sequence @@ opts]]]];
zero6 = ConstantArray[0, 6];
vals0 = Table[PiRay[k, zero6, hV], {k, 0, 11}];
Do[Print["  ray k = ", k, ": Pi_k(0) numerically ", N[vals0[[k + 1]], 15], "  closed form ", N[P0[k, hV], 15], tm[]], {k, 0, 11}];
chk["Pi_k(0) equals the closed form e^{i pi h k} (1/6) G(-h, 0) on all twelve rays (the detoured ones included: the detour does not change the tau = 0 value), to 1e-20",
  Max[Table[Abs[vals0[[k + 1]]/P0[k, hV] - 1], {k, 0, 11}]] < 10^-20];
ctrl["with the phase convention e^{-i pi h k} instead the values do not match at k = 1", Abs[vals0[[2]]/(Exp[-I Pi hV] Gf[-hV, 0]/6) - 1] > 10^-3];
(* the derivative numerics are made on numRays (4th argument; default the chosen seven): a sweep of 12 integrals per ray, to be run in parallel *)
numRays = If[Length[args] >= 4, ToExpression[args[[4]]], chosen];
Print["  derivative numerics on the rays ", numRays];
(* the error is measured relative to the scale |h Pi_k(0)| of the derivatives: on the clean rays the [4]-derivative vanishes exactly (the [4] insertion
   3(mu^3 + mu^-3) is odd on the ray, cos(pi k/2) = 0), so a relative error is not defined there *)
derivRows = Table[Module[{p0 = vals0[[k + 1]], scale = Abs[hV vals0[[k + 1]]], rows},
    rows = Table[Module[{e = eps UnitVector[6, c], pp, pm, cd},
       pp = PiRay[k, e, hV]; pm = PiRay[k, -e, hV]; cd = (pp - pm)/(2 eps);
       {cd, dPi[k, c, hV], Abs[cd - dPi[k, c, hV]]/scale}], {c, 6}];
    Print["  ray k = ", k, ": |central difference - closed form| / |h Pi_k(0)| per sector: ", sf /@ rows[[All, 3]], tm[]];
    {k, rows}], {k, numRays}];
chk["on the rays " <> ToString[numRays] <> " the central differences of Pi_k in the six tau-directions equal the closed-form derivatives h e^{i pi (h-1) k} sum_n a_{c,n} e^{i pi n k/6} G(1-h, n/6)/6 to 1e-10 of |h Pi_k(0)|",
  derivRows =!= {} && And @@ Flatten[Table[r[[3]] < 10^-10, {dr, derivRows}, {r, dr[[2]]}]]];
chk["non-vacuity: on the clean rays among them the [4]-derivative is exactly zero in closed form and below 1e-10 numerically, while the other five derivatives are of order |h Pi_k(0)|",
  And @@ Table[If[OddQ[dr[[1]]], dr[[2, 2, 2]] == 0 && dr[[2, 2, 3]] < 10^-10 && Min[Abs[dr[[2, {1, 3, 4, 5, 6}, 2]]]]/Abs[hV vals0[[dr[[1]] + 1]]] > 10^-3, True], {dr, derivRows}]];
Module[{k = First[Select[chosen, EvenQ]], c = 3, e, pip, pim, cdi},
  If[k === Missing[] || k === None, Print["  (no even ray among the chosen: the imaginary-step check is made at k = 0)"]; k = 0];
  e = eps UnitVector[6, c]; pip = PiRay[k, I e, hV]; pim = PiRay[k, -I e, hV]; cdi = (pip - pim)/(2 I eps);
  Print["  imaginary-step central difference at the detoured ray k = ", k, " in the direction ", secN[[c]], ": |ratio - 1| = ", sf[Abs[cdi/dPi[k, c, hV] - 1]]];
  chk["at a detoured ray the central difference along an imaginary step also equals the closed form (analyticity in tau at first order)", Abs[cdi/dPi[k, c, hV] - 1] < 10^-10]];
(* the two detours (Im u > 0 / Im u < 0) differ by the loop around the special point on the sheet. At a TACNODE the loop encloses the four
   branch points of the local conic (a nodal rational curve) and bounds on it. At a LINE POINT the sheet Lambda_B is REGULAR (Lambda_B = 2 +
   O(tau)): in the inner scaling mu - 1 = tau X the curve degenerates to the line Lambda = 2 times the pole sheet Lambda = -2 (X - l_1)(X - l_2)
   (X - l_3)/X^3 (the three zeros e^{<omega,X>} -> 1 and the triple pole), which cross at two nodes; the six branch points near the line point
   are the resolved nodes, and a loop around a resolved node bounds an annulus between the two sheets on which the integrand is regular. So the
   two detours give the SAME period at both kinds of special point, for every small tau (the loop is a trivial twisted cycle). What does change
   the cycle is a detour that encloses a ZERO of Lambda_B (a branch point of the integrand Lambda^h): the nearest ones sit at u = +-i pi/12
   (mu^12 = -1), so a detour of radius 3/10 > pi/12 gives a genuinely different period (with the logarithm of Lambda continued along the arc). *)
(* the comparison uses tau = 1e-4 e_[3] and the radius dlC = 1/5: larger than the distance of the branch points that emerge from the special
   point (about |tau|/3 at a line point, |tau|^{1/2} at a tacnode) and smaller than pi/12 = 0.2618. The census of the branch points (roots
   of the discriminant p_b^2 - 4 p_a p_c, six of which sit at mu = 0) inside |u| < dlC and in dlC <= |u| < pi/12 makes the comparison
   non-vacuous; the control is the detour of radius 3/10 around the zero. *)
Module[{kT = If[MemberQ[chosen, 2], 2, If[MemberQ[chosen, 6], 6, 10]], kL = If[MemberQ[chosen, 0], 0, If[MemberQ[chosen, 4], 4, 8]], c = 3, ec = 10^-4, dlC = 1/5, dlZ = 3/10, e, res, bpCensus, cen, pUpZ, pDownZ},
  bpCensus[k_, tau_] := Module[{cl = coeffs[tau], pb, pc, pal, dl, rts, us, inside},
     pb = PadRight[cl[[1]], 28]; pc = PadRight[cl[[2]], 28]; pal = PadRight[CoefficientList[mu^9 (mu^3 - 1)^3, mu], 28];
     dl = Drop[ListConvolve[pb, pb, {1, -1}, 0] - 4 ListConvolve[pal, pc, {1, -1}, 0], 6];
     rts = mu /. NSolve[Fold[#1 mu + #2 &, 0, Reverse[dl]] == 0, mu, WorkingPrecision -> 30];
     us = Table[Module[{u = Log[r] - I Pi k/6}, u - 2 Pi I Round[Im[u]/(2 Pi)]], {r, rts}];
     inside = Select[us, Abs[#] < dlC &];
     {Length[rts], Length[inside], Count[us, u_ /; dlC <= Abs[u] < Pi/12], If[inside === {}, 0, Max[Abs[inside]]]}];
  cen = Table[{k, bpCensus[k, ec UnitVector[6, c]]}, {k, {kT, kL}}];
  Do[Print["  branch-point census at ray k = ", cc[[1]], ", tau = 1e-4 e_[3]: ", cc[[2, 1]], " nonzero roots of the discriminant; ", cc[[2, 2]],
     " inside |u| < ", dlC, " (max |u| = ", sf[cc[[2, 4]]], "); ", cc[[2, 3]], " in [", dlC, ", pi/12)"], {cc, cen}];
  chk["the detour of radius 1/5 encloses exactly the branch points of the special point (4 at the tacnode ray, 6 at the line ray) and none lies in the annulus 1/5 <= |u| < pi/12 (the census is non-vacuous)",
    cen[[1, 2, 1]] == 42 && cen[[2, 2, 1]] == 42 && cen[[1, 2, 2]] == 4 && cen[[2, 2, 2]] == 6 && cen[[1, 2, 3]] == 0 && cen[[2, 2, 3]] == 0];
  e = eps UnitVector[6, c];
  res = Table[Module[{pUp, pDown, dUp, dDown, pUpE, pDownE},
      pUp = PiRay[k, e, hV, 1]; pDown = PiRay[k, e, hV, -1]; dUp = (pUp - PiRay[k, -e, hV, 1])/(2 eps); dDown = (pDown - PiRay[k, -e, hV, -1])/(2 eps);
      pUpE = PiRay[k, ec UnitVector[6, c], hV, 1, dlC]; pDownE = PiRay[k, ec UnitVector[6, c], hV, -1, dlC];
      Print["  detoured ray k = ", k, " (", If[EvenQ[k/2], "line point", "tacnode"], "): upper vs lower semicircle: first derivatives agree to ", sf[Abs[dUp/dDown - 1]],
        ";  values at tau = 1e-4 e_", secN[[c]], " with radius ", dlC, " differ by ", sf[Abs[pUpE - pDownE]], " (relative ", sf[Abs[pUpE/pDownE - 1]], ")", tm[]];
      {k, Abs[dUp/dDown - 1], Abs[pUpE/pDownE - 1], pUpE}], {k, {kT, kL}}];
  chk["at both detoured rays the two detours give the same first derivative to 1e-10", And @@ (#[[2]] < 10^-10 & /@ res)];
  chk["at the tacnode ray k = " <> ToString[kT] <> " and at the line ray k = " <> ToString[kL] <> " the two detours of radius 1/5 give the same period at tau = 1e-4 e_[3] to 1e-18 (the loop around the special point is a trivial twisted cycle on the sheet Lambda_B)", res[[1, 3]] < 10^-18 && res[[2, 3]] < 10^-18];
  pUpZ = PiRay[kL, ec UnitVector[6, c], hV, 1, dlZ]; pDownZ = PiRay[kL, ec UnitVector[6, c], hV, -1, dlZ];
  Print["  ray k = ", kL, ", detours of radius 3/10 (around the zeros of Lambda_B at u = +-i pi/12, logarithm continued along the arc): upper/lower vs radius 1/5: ",
    sf[Abs[pUpZ/res[[2, 4]] - 1]], ", ", sf[Abs[pDownZ/res[[2, 4]] - 1]], ";  upper vs lower: ", sf[Abs[pUpZ/pDownZ - 1]], tm[]];
  ctrl["a detour of radius 3/10, which encloses a zero of Lambda_B (a branch point of the integrand), is a genuinely different twisted cycle: the periods differ from the radius-1/5 one and from each other by more than 1e-3 relative",
    Abs[pUpZ/res[[2, 4]] - 1] > 10^-3 && Abs[pDownZ/res[[2, 4]] - 1] > 10^-3 && Abs[pUpZ/pDownZ - 1] > 10^-3]];

(* ============================== S3 ============================== *)
section["S3  the Jacobian B"];
Bnum = Table[Join[{vals0[[k + 1]]/zV}, Table[Sum[MN[[c, g]] Select[derivRows, #[[1]] == k &][[1, 2, c, 1]], {c, 6}], {g, 6}]], {k, numRays}];
BclNum = Table[Bcf[k, hV, zV], {k, numRays}];
Bcl = Table[Bcf[k, hV, zV], {k, chosen}];
Print["  rows ", numRays, ": max |B_num/B_closed - 1| over the entries: ", sf[Max[Abs[Bnum/BclNum - 1]]], ";  |det B| of the chosen seven (closed form) = ", sf[Abs[Det[Bcl]]]];
chk["the numerical Jacobian rows (values/z and x-derivatives) agree with the closed form entrywise to 1e-10", Max[Abs[Bnum/BclNum - 1]] < 10^-10];
Global`pkgPut[{"nu" -> nuV, "z" -> zV, "h" -> hV, "chosen" -> chosen, "Bclosed" -> Bcl, "Bnum" -> Bnum, "vals0" -> vals0, "derivRows" -> derivRows,
   "recipe" -> "row k of B: {e^{i pi h k} G(-h,0)/(6 z), sum_c M_{cg} h e^{i pi (h-1) k} sum_n a_{c,n} e^{i pi n k/6} G(1-h, n/6)/6}, G(s,b) = Gamma((s+b)/2)Gamma((s-b)/2)/(2 Gamma(s)), iota_B[c] = sum_n a_{c,n} mu^n, tau = M x",
   "note" -> "Part B of the E6 integral structure: the ray periods on the sheet Lambda_B (branch e^{i pi h k} ((-1)^k Lambda)^h; even rays detoured above u = 0 with delta = 1/20), their 1-jets at the orbifold point in the orbifold coordinates x, the chosen seven rays"},
  dataDir <> "/e6lg-rays.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
