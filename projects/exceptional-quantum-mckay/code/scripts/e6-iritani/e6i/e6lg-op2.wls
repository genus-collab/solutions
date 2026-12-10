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
(* e6lg-op2.wls : the orbifold-point data of the E6 mirror curve for the integral-structure computation (Part B, step B0).
   The curve (eq:E6P): P = p_a Lambda^2 + p_b Lambda + p_c, p_a = mu^9 (mu^3-1)^3, p_b = mu^3 Q^[1](mu; Y(tau)), p_c = Q(mu; tau),
   Q = prod over the 27 weights of (e^{<omega,X>} - mu), X = xi + Minv.tau, <alpha_k, xi> = -2 pi i n_k/24 (convention X = x + xi).
   At tau = 0: P = p_a (Lambda - Lambda_A)(Lambda - Lambda_B), Lambda_A = -(t + 1/t), Lambda_B = t^2 + t^-2, t = mu^3.
   S1  exact orbifold-point data over Q(zeta_24): the 27 phases e^{<omega,xi>} and linear forms d<omega,X>/dtau_g, Y(0), Q(0), dQ, dY, dQ^[1].
   S2  the first-order insertions iota_K[c] = d_{tau_c} Lambda_K = -d_c P/d_Lambda P on both sheets, exactly: on B six Laurent polynomials,
       on A five Laurent polynomials and iota_A[4] = 0 (n = k(1 - 2 f_1) = 3/2 is not an integer): the structure of lem:E8ins with k = 6, 3.
   S3  the census of the 18 critical points of Lambda at tau = 0 (twelve on B at mu^12 = 1, six on A at mu^6 = 1): kind (clean / tacnode /
       line), the read-off 2 iota(mu0)/Lambda0 in the six sectors, and its matching with the seven central characters; at the three
       tacnodes (mu^3 = -1, Lambda0 = 2, sheets of parameters (k1,k2) = (3,6)) the harmonic combinations ell_+ = (k2 b_A + k1 b_B)/(k1+k2),
       ell_- = (k2 b_A - k1 b_B)/(k2-k1) are the central characters of the branches 3 and 1 (the rule of lem:E8tacmodel(c)).
   S4  the local structure at the tacnodes: P_1 := d_tau P has no term of weight < 2 (x, s, L of weights 1/2, 1, 1), its weight-2 part is
       -R_0 (gamma L + delta x^2) with gamma = iota_A + iota_B, delta = -(a_B iota_A + a_A iota_B), a_A = 9, a_B = 18, R_0 = p_a(mu0)
       (the conic of lem:E8tacmodel), and the odd-part condition iota_A'(0)/k1^2 = iota_B'(0)/k2^2 holds in every sector.
   Writes data/e6lg-op.m.  Every control must be detected.  PASS/FAIL, exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, "   [t = ", Round[AbsoluteTime[] - T0, 0.1], " s]"]);
spDir = Global`pkgSP <> "/e6i";
dataDir = spDir <> "/data"; proj = Global`pkgProj;
E6DIR = proj <> "/scripts/data/e6";
Print["e6lg-op2.wls   ", DateString[]];
data = Global`pkgGet[E6DIR <> "/e6-group-data.m"];
{irrNames, classNames, clSize, dims, chi, nodeChar, Cart, marks, posR, mB, M, Minv, ages} =
  {"irrNames", "classNames", "clSize", "dims", "chi", "nodeChar", "Cart", "marks", "posRoots", "mBeta", "Mmat", "Minv", "ages"} /. data;
cyc = w^8 - w^4 + 1;
redw[e_] := PolynomialRemainder[Expand[e], cyc, w];
wN = Exp[2 Pi I/24];
toC[e_] := Expand[e /. w -> wN];
refl[i_][v_] := v - (Cart . v)[[i]] UnitVector[6, i];
orbit[v0_] := FixedPoint[Union[#, Flatten[Table[refl[i] /@ #, {i, 6}], 1]] &, {v0}];
fw = Inverse[Cart]; orbs = orbit /@ fw; G1 = orbs[[1]];
chk["the Weyl orbits of the fundamental weights have sizes 27, 216, 720, 216, 27, 72", Length /@ orbs === {27, 216, 720, 216, 27, 72}];
Ys = {Y1, Y2, Y3, Y4, Y5, Y6};
q1c = {1, 0, -2 Y1, 3 Y6 + 20, Y1^2 - 2 Y2 - 13 Y5, -(Y6 Y1 + 9 Y1 + Y4), 2 Y3 + 12 Y1 Y5 - 21 Y6 - 150,
   5 Y2 - 10 Y1^2 - Y4 Y1 + 24 Y5 - Y5 Y6, Y5 Y1^2 + 3 Y6 Y1 + 26 Y1 - 13 Y5^2 + Y4 - 2 Y2 Y5,
   6 Y5 Y1 - Y1^3 + 3 Y2 Y1 - 6 Y3 + 3 Y4 Y5 + 48 Y6 + 343, 4 Y5 - 4 Y1^2 - 2 Y5^2 Y1 - Y4 Y1 - 3 Y2 + 3 Y5 Y6,
   2 Y5 Y1^2 - 3 Y6 Y1 - 4 Y1 + 4 Y5^2 + 3 Y4 + Y2 Y5, Y5^3 - 6 Y1 Y5 - 3 Y4 Y5 - 3 Y1 Y2 + 6 Y3 - 48 Y6 - 343,
   13 Y1^2 - Y5^2 Y1 + 2 Y4 Y1 - Y2 - 26 Y5 - 3 Y5 Y6, 10 Y5^2 + Y2 Y5 - 24 Y1 - 5 Y4 + Y1 Y6, -2 Y3 - 12 Y1 Y5 + 21 Y6 + 150,
   Y2 + 9 Y5 + Y5 Y6, -Y5^2 + 13 Y1 + 2 Y4, -3 Y6 - 20, 2 Y5, 0, -1};
Q1sym = Sum[q1c[[k + 1]] mu^k, {k, 0, 21}];
secN = {"[-1]", "[4]", "[3]", "[3']", "[6]", "[6']"};
fage = {1/2, 1/4, 1/3, 1/3, 1/6, 1/6};

(* ============================== S1 ============================== *)
section["S1  exact orbifold-point data"];
phase[c_] := w^Mod[-(c . marks), 24];                                       (* e^{<omega, xi>} *)
ell[c_, g_] := redw[Sum[(Cart . c)[[k]] Minv[[k, g]], {k, 6}]];              (* d<omega, X>/dtau_g, exact in Q(w) *)
phases = phase /@ G1; lin = Table[ell[G1[[j]], g], {j, 27}, {g, 6}];
YOP = Table[redw[Total[phase /@ orbs[[i]]]], {i, 6}];
QOP = Fold[redw[#1 (phase[#2] - mu)] &, 1, G1];
chk["Y(0) = (0,0,-6,0,0,-8) and Q(0) = (1-mu^3)^3 (1+mu^6)(1+mu^12)", YOP === {0, 0, -6, 0, 0, -8} && Expand[QOP - (1 - mu^3)^3 (1 + mu^6) (1 + mu^12)] === 0];
chk["nine of the 27 phases lie in {1, omega, omega^2} (the weights on the triple lines), three of them equal to 1", Count[phases, p_ /; MemberQ[{1, w^8, w^16}, p]] == 9 && Count[phases, 1] == 3];
dQ = Table[redw[Sum[lin[[j, g]] phases[[j]] PolynomialQuotient[QOP, phases[[j]] - mu, mu], {j, 27}]], {g, 6}];
chk["d_c Q is exact (the 27 polynomial divisions have zero remainder)", And @@ Table[redw[PolynomialRemainder[QOP, phases[[j]] - mu, mu]] === 0, {j, 27}]];
dY = Table[redw[Sum[ell[c, g] phase[c], {c, orbs[[i]]}]], {i, 6}, {g, 6}];
dQ1 = Table[redw[Sum[(D[Q1sym, Ys[[i]]] /. Thread[Ys -> YOP]) dY[[i, g]], {i, 6}]], {g, 6}];
chk["the Jacobian dY/dtau at the orbifold point has determinant 1 (thm:E6analyticF(o))", redw[Det[dY]] === 1];
Print["  dY/dtau (rows Y_1..Y_6, columns the six twisted sectors): ", dY];

(* ============================== S2 ============================== *)
section["S2  the insertions on both sheets"];
tt = mu^3;
numB = Table[redw[tt dQ[[g]] + (1 + tt^4) dQ1[[g]]], {g, 6}];              (* iota_B = -numB/denB, denB = t^2 (t-1)^3 (1+t)^2 (1-t+t^2) *)
numA = Table[redw[dQ[[g]] - (1 + tt^2) dQ1[[g]]], {g, 6}];                 (* iota_A = +numA/denA, denA = t (t-1)^3 (1+t)^2 (1-t+t^2) *)
denB = Expand[tt^2 (tt - 1)^3 (1 + tt)^2 (1 - tt + tt^2)];
denA = Expand[tt (tt - 1)^3 (1 + tt)^2 (1 - tt + tt^2)];
laurentOf[num_, den_, shift_] := Module[{q, r},                               (* num/den as a Laurent polynomial, or $Failed *)
   If[num === 0, Return[{}]];
   q = PolynomialQuotient[Expand[num mu^shift], den, mu]; r = redw[PolynomialRemainder[Expand[num mu^shift], den, mu]];
   If[r =!= 0, Return[$Failed]];
   CoefficientRules[redw[q], mu] /. ({e_} -> co_) :> {e - shift, redw[co]}];
iotaB = Table[laurentOf[-numB[[g]], denB, 60], {g, 6}];
iotaA = Table[laurentOf[numA[[g]], denA, 60], {g, 6}];
Print["  iota_B: ", Table[secN[[g]] -> If[iotaB[[g]] === $Failed, "not Laurent", Total[#[[2]] mu^#[[1]] & /@ iotaB[[g]]]], {g, 6}]];
Print["  iota_A: ", Table[secN[[g]] -> If[iotaA[[g]] === $Failed, "not Laurent", Total[#[[2]] mu^#[[1]] & /@ iotaA[[g]]]], {g, 6}]];
iotaB = Sort /@ iotaB; iotaA = Sort /@ iotaA;
chk["on B all six insertions are Laurent polynomials: 1, 3(mu^3 + mu^-3), -2 mu^-2, -2 mu^2, -2 mu^-4, -2 mu^4",
  iotaB === {{{0, 1}}, {{-3, 3}, {3, 3}}, {{-2, -2}}, {{2, -2}}, {{-4, -2}}, {{4, -2}}}];
chk["on A the insertions are Laurent polynomials, 1, 0, -mu, -mu^-1, mu^2, mu^-2: iota_A[4] vanishes identically (n = 3(1 - 2/4) is not an integer)",
  iotaA === {{{0, 1}}, {}, {{1, -1}}, {{-1, -1}}, {{2, 1}}, {{-2, 1}}}];
chk["the exponents obey |n|/k = 1 - 2 f_1(c) on both sheets (k = 6 on B, 3 on A), the structure of lem:E8ins",
  And @@ Flatten[Table[AllTrue[iotaB[[g]], Abs[#[[1]]]/6 == 1 - 2 fage[[g]] &] && AllTrue[iotaA[[g]], Abs[#[[1]]]/3 == 1 - 2 fage[[g]] &], {g, 6}]]];
ctrl["a perturbed numerator is NOT a Laurent polynomial (the exact divisions are non-vacuous)", laurentOf[-numB[[3]] + mu^7, denB, 60] === $Failed];

(* ============================== S3 ============================== *)
section["S3  the census of the critical points at tau = 0"];
wch = Table[redw[clSize[[i]] chi[[al, i]]/dims[[al]]], {al, 7}, {i, 2, 7}];   (* w^(alpha)_c *)
wchN = N[toC[wch], 30];
evalIota[terms_, mu0_] := Total[toC[#[[2]]] mu0^#[[1]] & /@ terms];
critTable = {};
Do[Module[{K = cp[[1]], k = cp[[2]], mu0, mu0E, lam0, s, iota, ro, kind, single, pair},
   mu0E = If[K == "B", w^Mod[2 k, 24], w^Mod[4 k, 24]]; mu0 = N[toC[mu0E], 30];
   lam0 = If[K == "B", Round[Re[mu0^6 + mu0^-6]], Round[Re[-(mu0^3 + mu0^-3)]]];
   iota = If[K == "B", iotaB, iotaA];
   ro = Table[2 evalIota[iota[[g]], mu0]/lam0, {g, 6}];
   kind = Which[Abs[mu0^3 + 1] < 10^-20, "tacnode", Abs[mu0^3 - 1] < 10^-20, "line", True, "clean"];
   single = Select[Range[7], Max[Abs[wchN[[#]] - ro]] < 10^-20 &];
   pair = Select[Subsets[Range[7], {2}], Max[Abs[(wchN[[#[[1]]]] + wchN[[#[[2]]]])/2 - ro]] < 10^-20 &];
   AppendTo[critTable, {"sheet" -> K, "k" -> k, "mu0" -> mu0E, "L0" -> lam0, "kind" -> kind, "readoff" -> Chop[ro, 10^-25],
     "single" -> irrNames[[single]], "pair" -> Map[irrNames[[#]] &, pair]}];
   Print["  ", K, " k = ", k, ": mu0 = w^", Exponent[mu0E, w], ", Lambda0 = ", lam0, ", ", kind, ";  read-off ", Chop[N[ro, 5], 10^-10],
     ";  single ", If[single === {}, "none", irrNames[[single]]], ";  pair ", If[pair === {}, "none", Map[irrNames[[#]] &, pair]]]],
  {cp, Join[Table[{"B", k}, {k, 0, 11}], Table[{"A", k}, {k, 0, 5}]]}];
getCT[K_, k_] := Select[critTable, ("sheet" /. #) === K && ("k" /. #) == k &][[1]];
chk["on B: the six clean points (k odd, Lambda0 = -2) read off 2 at k = 3, 9; 2' at k = 1, 7; 2'' at k = 5, 11",
  And @@ Table[("kind" /. getCT["B", k]) === "clean" && ("L0" /. getCT["B", k]) == -2, {k, 1, 11, 2}] &&
   Table[("single" /. getCT["B", k]), {k, {3, 9, 1, 7, 5, 11}}] === {{"2"}, {"2"}, {"2'"}, {"2'"}, {"2''"}, {"2''"}}];
chk["on B: the three line points (k = 0, 4, 8, Lambda0 = 2) read off the averages of the pairs {1',1''}, {1,1''}, {1,1'}",
  Table[("kind" /. getCT["B", k]), {k, {0, 4, 8}}] === {"line", "line", "line"} && Table[("pair" /. getCT["B", k]), {k, {0, 4, 8}}] === {{{"1'", "1''"}}, {{"1", "1''"}}, {{"1", "1'"}}}];
chk["on B: the three tacnode points (k = 2, 6, 10, Lambda0 = 2) read off no central character and no pair average",
  And @@ Table[("kind" /. getCT["B", k]) === "tacnode" && ("single" /. getCT["B", k]) === {} && ("pair" /. getCT["B", k]) === {}, {k, {2, 6, 10}}]];
chk["on A: the points with mu0^3 = -1 (k = 1, 3, 5) are the same tacnodes, the others (k = 0, 2, 4) lie on the lines",
  Table[("kind" /. getCT["A", k]), {k, 0, 5}] === {"line", "tacnode", "line", "tacnode", "line", "tacnode"}];
(* the tacnode rule of lem:E8tacmodel(c): ell_+ = (k2 b_A + k1 b_B)/(k1 + k2), ell_- = (k2 b_A - k1 b_B)/(k2 - k1) with k1 = 3 (A), k2 = 6 (B) *)
tacRows = Table[Module[{kB = 2 j, kA = j, bB, bA, ellP, ellM, mP, mM},
    bB = "readoff" /. getCT["B", kB]; bA = "readoff" /. getCT["A", kA];
    ellP = (6 bA + 3 bB)/9; ellM = (6 bA - 3 bB)/3;
    mP = Select[Range[7], Max[Abs[wchN[[#]] - ellP]] < 10^-20 &]; mM = Select[Range[7], Max[Abs[wchN[[#]] - ellM]] < 10^-20 &];
    Print["  tacnode mu0 = w^", Exponent["mu0" /. getCT["B", kB], w], ": b_B = ", Chop[N[bB, 5], 10^-10], ", b_A = ", Chop[N[bA, 5], 10^-10],
      ";  ell_+ = ", Chop[N[ellP, 5], 10^-10], " -> ", irrNames[[mP]], ";  ell_- = ", Chop[N[ellM, 5], 10^-10], " -> ", irrNames[[mM]]];
    {kB, "mu0" /. getCT["B", kB], bA, bB, ellP, ellM, irrNames[[mP]], irrNames[[mM]]}], {j, {1, 3, 5}}];
chk["at each of the three tacnodes ell_+ is the central character of 3, and ell_- that of 1 at mu0 = -1 (w^12), of 1'' at w^4 and of 1' at w^20 (the twist permutes the three tacnodes): the branch content of the deformed census of e6lg-curve.wls",
  (#[[7]] === {"3"} & /@ tacRows) === {True, True, True} && (#[[8]] & /@ tacRows) === {{"1''"}, {"1"}, {"1'"}}];
ctrl["the naive sum b_A + b_B matches no central character at any tacnode",
  And @@ Table[Select[Range[7], Max[Abs[wchN[[#]] - (tr[[3]] + tr[[4]])]] < 10^-20 &] === {}, {tr, tacRows}]];

(* ============================== S4 ============================== *)
section["S4  the local structure at the tacnodes"];
(* P_1(x, L) := d_{tau_c} P at Lambda = 2 + L, mu = mu0 e^x, expanded to second order in x with L symbolic *)
nz[e_] := Chop[N[e, 30], 10^-20];                                            (* exact algebraic expressions are compared numerically *)
tacLocal = Table[Module[{kB = tr[[1]], mu0E = tr[[2]], mu0, R0, aA = 9, aB = 36, rows},   (* a_i = Lambda0 k_i^2/2 with Lambda0 = 2, k = 3 on A, 6 on B *)
    mu0 = toC[mu0E]; R0 = toC[mu0E^9 (mu0E^3 - 1)^3];
    rows = Table[Module[{P1, ser, c00, c10, c01, c20, iA, iB, gam, del, oddOK},
       P1 = toC[dQ[[g]]] + (2 + L) mu^3 toC[dQ1[[g]]];
       ser = Series[P1 /. mu -> mu0 Exp[x], {x, 0, 2}];
       c00 = nz[SeriesCoefficient[ser, 0] /. L -> 0]; c01 = Coefficient[SeriesCoefficient[ser, 0], L, 1];
       c10 = nz[SeriesCoefficient[ser, 1] /. L -> 0]; c20 = SeriesCoefficient[ser, 2] /. L -> 0;
       iA = evalIota[iotaA[[g]], mu0]; iB = evalIota[iotaB[[g]], mu0];
       gam = iA + iB; del = -(aB iA + aA iB);
       oddOK = Abs[Total[#[[1]] toC[#[[2]]] mu0^#[[1]] & /@ iotaA[[g]]]/9 - Total[#[[1]] toC[#[[2]]] mu0^#[[1]] & /@ iotaB[[g]]]/36] < 10^-20;
       {secN[[g]], c00, c10, nz[c01 + R0 gam], nz[c20 + R0 del], oddOK, nz[R0 gam], nz[R0 del]}], {g, 6}];
    Print["  tacnode mu0 = w^", Exponent[mu0E, w], ": per sector {c_00, c_10, c_01 + R_0 gamma, c_20 + R_0 delta, odd-part condition}: ", rows[[All, 2 ;; 6]]];
    {kB, rows}], {tr, tacRows}];
chk["at the three tacnodes P_1 has no term of weight < 2 (c_00 = c_10 = 0 in every sector) and its weight-2 part is -R_0 (gamma L + delta x^2) with gamma = iota_A + iota_B, delta = -(a_B iota_A + a_A iota_B), a_A = 9, a_B = 36: the conic of lem:E8tacmodel",
  And @@ Flatten[Table[r[[2]] == 0 && r[[3]] == 0 && r[[4]] == 0 && r[[5]] == 0, {tl, tacLocal}, {r, tl[[2]]}]]];
chk["the weight-2 part is not trivial: R_0 gamma or R_0 delta is nonzero in every sector (non-vacuity)",
  And @@ Flatten[Table[Abs[r[[7]]] + Abs[r[[8]]] > 1/10, {tl, tacLocal}, {r, tl[[2]]}]]];
chk["the odd-part condition iota_A'(0)/k1^2 = iota_B'(0)/k2^2 holds in every sector at every tacnode (the hypothesis of prop:E8tacmaster)",
  And @@ Flatten[Table[r[[6]], {tl, tacLocal}, {r, tl[[2]]}]]];
ctrl["with a_A, a_B exchanged (9 <-> 36) the weight-2 identification fails at the first tacnode in some sector",
  Module[{mu0 = toC[tacRows[[1, 2]]], R0 = toC[tacRows[[1, 2]]^9 (tacRows[[1, 2]]^3 - 1)^3], bad = False},
   Do[Module[{P1, ser, c20, iA, iB, del}, P1 = toC[dQ[[g]]] + (2 + L) mu^3 toC[dQ1[[g]]]; ser = Series[P1 /. mu -> mu0 Exp[x], {x, 0, 2}];
      c20 = SeriesCoefficient[ser, 2] /. L -> 0; iA = evalIota[iotaA[[g]], mu0]; iB = evalIota[iotaB[[g]], mu0]; del = -(9 iA + 36 iB);
      If[Abs[N[c20 + R0 del, 30]] > 10^-10, bad = True]], {g, 6}]; bad]];

section["data file"];
Global`pkgPut[{"iotaB" -> iotaB, "iotaA" -> iotaA, "critTable" -> critTable, "tacRows" -> tacRows, "phases" -> phases, "lin" -> lin, "dY" -> dY, "dQ" -> dQ, "dQ1" -> dQ1,
   "YOP" -> YOP, "QOP" -> QOP, "q1c" -> q1c, "wch" -> wch, "fage" -> fage,
   "note" -> "E6 orbifold-point data over Q(zeta_24) (w mod w^8 - w^4 + 1, convention X = x + xi): iotaB/iotaA = {exponent, coefficient} lists per sector ([-1],[4],[3],[3'],[6],[6']); critTable entries sheet, k (mu0 = e^{2 pi i k/12} on B, e^{2 pi i k/6} on A, as powers of w), L0, kind, readoff = 2 iota(mu0)/L0, single/pair matches; tacRows {kB, mu0, b_A, b_B, ell_+, ell_-, branch of ell_+, branch of ell_-}; phases and lin = the 27 values e^{<omega,xi>} and d<omega,X>/dtau_g; dY, dQ, dQ1 the first-order data; q1c the coefficients of Q^[1] in Y"},
  dataDir <> "/e6lg-op.m"];
Print["  written ", dataDir, "/e6lg-op.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
