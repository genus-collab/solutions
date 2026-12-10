(* [work] location block inserted by the archive builder (4 Oct 2026; see work/README.md): Global`TCWork = the nearest folder above this file that holds TCWORK-ROOT.txt (the work/ folder), Global`TCProj = its parent (the project folder), found from $InputFileName (file read by Get) or else from the first element of $ScriptCommandLine (wolframscript -file, tc-launch.wls); the laptop paths of the original are written as Global`TCWork <> "..." and Global`TCProj <> "..." (work/REWRITES.tsv).  NON-FATAL variant (fix pass, 4 Oct 2026), used because this file locates its own folder: outside a work/ tree both are set to the non-existent folder /TCWORK-ROOT-NOT-FOUND (a NOTE goes to stderr) and the file continues, as the original did on a machine without the laptop paths. *)
Module[{tcC, tcF, tcR = "", tcD, tcP, tcN}, tcC = Select[{If[StringQ[$InputFileName], $InputFileName, ""], If[ListQ[$ScriptCommandLine] && Length[$ScriptCommandLine] > 0 && StringQ[First[$ScriptCommandLine]], First[$ScriptCommandLine], ""]}, # =!= "" &]; Do[tcD = DirectoryName[ExpandFileName[tcF]]; tcN = 0; While[tcR === "" && StringQ[tcD] && tcD =!= "" && tcN++ < 200, If[FileExistsQ[FileNameJoin[{tcD, "TCWORK-ROOT.txt"}]], tcR = tcD, tcP = ParentDirectory[tcD]; tcD = If[tcP === tcD, "", tcP]]]; If[tcR =!= "", Break[]], {tcF, tcC}]; Which[tcR =!= "", Global`TCWork = StringReplace[StringReplace[tcR, "\\" -> "/"], RegularExpression["/+$"] -> ""]; Global`TCProj = StringReplace[ParentDirectory[Global`TCWork], "\\" -> "/"], StringQ[Global`TCWork] && FileExistsQ[FileNameJoin[{Global`TCWork, "TCWORK-ROOT.txt"}]], Null, True, Global`TCWork = "/TCWORK-ROOT-NOT-FOUND/work"; Global`TCProj = "/TCWORK-ROOT-NOT-FOUND"; WriteString["stderr", "NOTE  [work] no TCWORK-ROOT.txt in any folder above " <> ToString[tcC] <> ": this file locates its own folder and runs outside the archived work/ tree; its former laptop paths (Global`TCWork, Global`TCProj) point to the non-existent folder /TCWORK-ROOT-NOT-FOUND\n"]]];
(* e8lg-rays.wls (v2: the nine rays chosen greedily among all sixty, special ones detoured; see S2) : Part B for E8 -- the orbifold-point Jacobian of nine ray periods on the top sheet C_30 of the E8 curve.
   The curve (eq:E8P): P(mu, Lambda; u) = P_0(mu; u - Lambda e_3), degree 9 in Lambda, 240 in mu; C_30: Lambda = mu^30 + mu^-30 at tau = 0.
   Rays R_m = {mu = e^{i pi m/30} e^u}, m = 0..59, on C_30 (Lambda = (-1)^m 2 cosh 30u), branch Lambda^h := e^{i pi h m} ((-1)^m Lambda)^h.
   The insertions on C_30 are those of lem:E8ins (data/e8/e8lg-ins.m): iota_[-1] = 1, iota_c = a_c (mu^{n_c} + mu^{-n_c}), n_c = 30 (1 - 2 f_1(c)).
   The sixteen clean points of lem:E8OP(a) are at odd m; on odd rays mu^15 = +-i e^{15u}, so iota_[4] = 15 (mu^15 + mu^-15) is odd in u and the
   [4]-column of B vanishes on every clean ray: at least one EVEN ray is needed.  The even ray used is a tacnode ray Q & C_30 (lem:E8OP(b),
   Lambda_0 = 2), detoured at u = 0 along the semicircle of radius r = 1/25 (the zeros of Lambda_{C_30} nearest to u = 0 are at u = +-i pi/60 = +-0.052 i,
   outside the semicircle, so the tau = 0 integrand h Lambda^{h-1} iota is analytic inside and the detour is invisible in the closed form).
   S1  the insertions and the read-offs at the sixteen clean points (w^(2), w^(2')); the insertion structure.
   S2  closed forms Pi_m(0) = e^{i pi h m} G(-h, 0)/30, d_{tau_c} Pi_m(0) = h e^{i pi (h-1) m} sum_n a_{c,n} e^{i pi n m/30} G(1-h, n/30)/30; the rank of the
       clean rows (8, the [4]-column being zero) and the best-conditioned choice of eight clean rays plus one tacnode ray.
   S3  numerics at (nu, z) = (1, -10/7 + i/7) with the EXACT third-order Taylor polynomial of P at u(xi) (data/e8/curveE8-op.m, e8-prep.m):
       P(mu, Lambda; cfpt + du) = P(mu, Lambda - du_3; cfpt + du'), expanded to order 3 in du' (du'_3 = 0); Pi_m(0) for the clean rays and the
       tacnode ray against the closed form; central differences in du = +- eps L_W e_c for the nine chosen rays (both detour sides for the
       tacnode ray).  Writes data/e8lg-rays.m.  PASS/FAIL, exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sf[x_] := ToString[N[x, 4], InputForm];
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
dataDir = spDir <> "/data"; pkgData = (Global`TCProj <> "/scripts/data/e8");
args = Rest[$ScriptCommandLine];
nuV = If[Length[args] >= 1, ToExpression[args[[1]]], 1]; zV = If[Length[args] >= 2, ToExpression[args[[2]]], -10/7 + I/7]; hV = 2 nuV/zV;
Print["e8lg-rays.wls   ", DateString[], "   nu = ", nuV, ", z = ", zV, ", h = ", N[hV, 6]];
gd = Get[pkgData <> "/e8-group-data.m"];
{irrNames, ages, wch, M, LW, cfpt} = {"irrNames", "ages", "wch", "Mmat", "LW", "cfpt"} /. gd;
wN = Exp[2 Pi I/120]; toC[e_] := Expand[e /. w -> wN];
fage = ages[[2 ;; 9, 1]];
insData = "insertions" /. Get[pkgData <> "/e8lg-ins.m"];
c30 = First[Select[insData, #[[1]] === "C30" &]];
ins30 = c30[[6]] /. c30[[3]] -> mu;
iotaB = Table[Module[{e = Expand[ins30[[c]]]}, Select[Table[{n, Coefficient[e mu^60, mu, n + 60]}, {n, -60, 60}], #[[2]] =!= 0 &]], {c, 8}];
secNames = {"[-1]", "[4]", "[3]", "[6]", "[5]", "[5']", "[10]", "[10']"};
Do[Print["  iota_", secNames[[c]], " (f1 = ", fage[[c]], ") on C_30 = ", Expand[ins30[[c]]]], {c, 8}];
chk["the insertions on C_30: iota_[-1] = 1 and |n| = 30 (1 - 2 f_1(c)) in every other sector", Expand[ins30[[1]]] === 1 &&
   And @@ Table[Union[Abs[iotaB[[c, All, 1]]]] === {30 (1 - 2 fage[[c]])}, {c, 2, 8}]];

(* ============================== S1  read-offs ============================== *)
section["S1  the read-offs at the sixteen clean points of lem:E8OP(a)"];
clean2 = {1, 11, 19, 29, 31, 41, 49, 59}; clean2p = {7, 13, 17, 23, 37, 43, 47, 53}; clean = Sort[Join[clean2, clean2p]];
tacQ = {4, 8, 16, 28, 32, 44, 52, 56};
wchN = N[toC[wch], 30];
readoff[m_] := Module[{m0 = Exp[I Pi m/30], L0 = (-1)^m 2}, Table[N[2 (ins30[[c]] /. mu -> m0)/L0, 30], {c, 8}]];
matchB[m_] := Select[Range[9], Max[Abs[readoff[m] - wchN[[#, 2 ;; 9]]]] < 10^-20 &];
Print["  branches read off: m in ", clean2, " -> ", irrNames[[Flatten[matchB /@ clean2]]], ";  m in ", clean2p, " -> ", irrNames[[Flatten[matchB /@ clean2p]]]];
chk["the read-offs at the sixteen clean points are w^(2) (first eight) and w^(2') (other eight), in all eight sectors",
  Flatten[matchB /@ clean2] === ConstantArray[First[Flatten[Position[irrNames, "2"]]], 8] && Flatten[matchB /@ clean2p] === ConstantArray[First[Flatten[Position[irrNames, "2'"]]], 8]];


(* ============================== S2  closed forms, census, and the choice (v2) ============================== *)
section["S2  closed forms, the census of the sixty critical points of C_30, and the choice of nine rays"];
(* v2: a CLEAN ray's row of B is its value times a vector fixed by its branch (master identity), so the sixteen clean rays span only two directions
   (branches 2, 2'); the nine rays are chosen greedily among all sixty rays, special ones detoured along |u| = 1/25 *)
cd0 = Get[pkgData <> "/curveE8-op.m"]; Pe = "Pe" /. cd0;
P0L = Expand[Sum[(-Lam)^(e - 1) Pe[[e]], {e, Length[Pe]}]];                        (* the notebook lambda = -Lambda *)
chk["at tau = 0 the curve contains the component C_30: P(mu, mu^30 + mu^-30) = 0", Expand[(P0L /. Lam -> mu^30 + mu^-30) mu^300] === 0];
cof30 = Together[P0L/(1 - Lam mu^30 + mu^60)];
chk["C_30 divides P at tau = 0 exactly (the cofactor is a polynomial)", PolynomialQ[cof30, {mu, Lam}]];
special = Table[Chop[N[cof30 /. {mu -> Exp[I Pi m/30], Lam -> (-1)^m 2}, 50], 10^-30] == 0, {m, 0, 59}];
Print["  special (collision) rays m = ", Flatten[Position[special, True]] - 1];
chk["the clean rays of lem:E8OP(a) are exactly the sixteen non-collision critical points of C_30", Sort[Flatten[Position[special, False]] - 1] === clean];
Gf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
P0cf[m_, h_] := Exp[I Pi h m] Gf[-h, 0]/30;
dPi[m_, c_, h_] := h Exp[I Pi (h - 1) m] Sum[t[[2]] Exp[I Pi t[[1]] m/30] Gf[1 - h, t[[1]]/30], {t, iotaB[[c]]}]/30;
Brow[m_, h_, z_] := N[Join[{P0cf[m, h]/z}, Table[dPi[m, c, h], {c, 8}]], 40];
rowN = Association[Table[m -> N[Brow[m, hV, zV]], {m, 0, 59}]];
chk["the [4]-column vanishes exactly on every clean (odd) ray", Max[Abs[Table[rowN[m][[3]], {m, clean}]]] < 10^-12];
rkClean = MatrixRank[Table[rowN[m], {m, clean}], Tolerance -> 10^-10]; rkAll = MatrixRank[Values[rowN], Tolerance -> 10^-10];
Print["  rank of the sixteen clean rows ", rkClean, " (the branches 2, 2'); rank of all sixty rows ", rkAll];
chk["the clean rows span exactly the two branch directions, all sixty rays span the nine dimensions", rkClean == 2 && rkAll == 9];
normRow[v_] := v/Norm[v];
chosen = Module[{sel = {}, rest = Range[0, 59], best}, Do[best = First[MaximalBy[rest, Module[{sv = SingularValueList[normRow /@ Table[rowN[r], {r, Append[sel, #]}]]}, If[Length[sv] < Length[sel] + 1, 0, Min[sv]]] &]];
    AppendTo[sel, best]; rest = DeleteCases[rest, best], {9}]; Sort[sel]];
Bcl = Table[Brow[m, hV, zV], {m, chosen}];
Print["  chosen rays ", chosen, ";  special (detoured) ", Select[chosen, special[[# + 1]] &], ";  condition ", sf[Module[{sv = SingularValueList[normRow /@ N[Bcl]]}, Min[sv]/Max[sv]]], ";  |det B| = ", sf[Abs[Det[Bcl]]], tm[]];
chk["the chosen nine rays give an invertible B", MatrixRank[normRow /@ N[Bcl], Tolerance -> 10^-10] == 9 && Abs[Det[Bcl]] > 10^-40];

(* ============================== S3  numerics ============================== *)
section["S3  numerics with the third-order Taylor polynomial of the curve"];
prep = Get[pkgData <> "/e8-prep.m"]; {D1, H2, C3} = {"D1", "H2", "C3"} /. prep;
Ptaylor[du_] := Module[{dl = du[[3]], var = {1, 2, 4, 5, 6, 7, 8}, dv, poly},
   dv = Association[Table[i -> du[[i]], {i, var}]];
   poly = P0L + Sum[dv[t[[1]]] t[[2]], {t, D1}]
     + Sum[If[t[[1]] == t[[2]], 1/2, 1] dv[t[[1]]] dv[t[[2]]] t[[3]], {t, H2}]
     + Sum[Module[{mlt = Length[Permutations[t[[1 ;; 3]]]]}, mlt/6 dv[t[[1]]] dv[t[[2]]] dv[t[[3]]] t[[4]]], {t, C3}];
   Expand[poly /. Lam -> Lam - dl]];
chk["the Taylor data at du = 0 reproduce P at the orbifold point", Expand[Ptaylor[ConstantArray[0, 8]] - P0L] === 0];
hp = 60; wp = 30; Umax = 3; epsD = 10^-12; rDet = 1/25;
coefsOf[Pp_] := Table[CoefficientList[Coefficient[Pp, Lam, j], mu, 241], {j, 0, 9}];
horner[cl_, m_] := Fold[#1 m + #2 &, 0, Reverse[cl]];
rootNear[cf_, m_, L0_] := Module[{a = Table[horner[cf[[j + 1]], m], {j, 0, 9}], L = L0, dL, it = 0, f, fp},
   While[it < 40, f = Sum[a[[j + 1]] L^j, {j, 0, 9}]; fp = Sum[j a[[j + 1]] L^(j - 1), {j, 1, 9}]; dL = f/fp; L = L - dL; it++; If[Abs[dL] < 10^-(hp - 8) Abs[L], Break[]]]; L];
lgB[u_] := If[Re[u] <= 0, -30 u + Log[1 + Exp[60 u]], 30 u + Log[1 + Exp[-60 u]]];
integrand[m_, cf_, h_][uu_?NumericQ] := Module[{u1 = SetPrecision[uu, hp], mm, L},
   mm = Exp[I Pi m/30] Exp[u1]; L = rootNear[cf, mm, mm^30 + mm^-30];
   N[Exp[I Pi h m] Exp[h (lgB[u1] + Log[(-1)^m L/(2 Cosh[30 u1])])], wp + 10]];
opts = {WorkingPrecision -> wp, PrecisionGoal -> 24, AccuracyGoal -> 40, MaxRecursion -> 30};
PiRay[m_, cf_, h_, side_: 1] := Module[{f = integrand[m, cf, h]}, If[! special[[m + 1]],
    NIntegrate[f[x], {x, -Umax, 0, Umax}, Evaluate[Sequence @@ opts]],
    NIntegrate[f[x], {x, -Umax, -rDet}, Evaluate[Sequence @@ opts]] + NIntegrate[f[x], {x, rDet, Umax}, Evaluate[Sequence @@ opts]]
     + NIntegrate[f[rDet Exp[I side ph]] I side rDet Exp[I side ph], {ph, Pi, 0}, Evaluate[Sequence @@ opts]]]];
cf0 = coefsOf[Ptaylor[ConstantArray[0, 8]]];
testRays = Union[chosen, clean[[{1, 9}]]];
vals0 = Table[PiRay[m, cf0, hV], {m, testRays}];
errs0 = Table[Abs[vals0[[i]]/P0cf[testRays[[i]], hV] - 1], {i, Length[testRays]}];
Print["  |Pi_m(0)/closed form - 1| on the rays ", testRays, ": ", sf /@ errs0, tm[]];
chk["Pi_m(0) = e^{i pi h m} G(-h, 0)/30 on the nine chosen rays (detoured ones included) and two clean ones to 1e-20", Max[errs0] < 10^-20];
ctrl["with the phase e^{-i pi h m} the value does not match at the first tested ray with m != 0 (at m = 0 both phases are 1)", Module[{i0 = First[Flatten[Position[testRays, x_ /; x != 0, {1}, 1]]]}, Abs[vals0[[i0]]/(Exp[-I Pi hV testRays[[i0]]] Gf[-hV, 0]/30) - 1] > 10^-3]];
cfPM = Table[{coefsOf[Ptaylor[epsD LW[[All, c]]]], coefsOf[Ptaylor[-epsD LW[[All, c]]]]}, {c, 8}];
Print["  curve coefficients at the sixteen perturbed points built", tm[]];
derivRows = Table[Module[{rows},
    rows = Table[Module[{pp = PiRay[m, cfPM[[c, 1]], hV], pm = PiRay[m, cfPM[[c, 2]], hV], cd}, cd = (pp - pm)/(2 epsD);
       {cd, dPi[m, c, hV], Abs[cd - dPi[m, c, hV]]/Abs[hV P0cf[m, hV]]}], {c, 8}];
    Print["  ray m = ", m, If[special[[m + 1]], " (detoured)", ""], ": |central difference - closed form|/|h Pi_m(0)| per sector ", sf /@ rows[[All, 3]], tm[]];
    {m, rows}], {m, chosen}];
chk["on the nine chosen rays the central differences equal the closed-form derivatives to 1e-10 of |h Pi_m(0)| in all eight sectors", And @@ Flatten[Table[r[[3]] < 10^-10, {dr, derivRows}, {r, dr[[2]]}]]];
chk["non-vacuity: every sector has a derivative of order |h Pi(0)| on at least one chosen ray", And @@ Table[Max[Table[Abs[dr[[2, c, 2]]]/Abs[hV P0cf[dr[[1]], hV]], {dr, derivRows}]] > 10^-3, {c, 8}]];
specCh = Select[chosen, special[[# + 1]] &];
If[specCh =!= {}, Module[{m = First[specCh], devs}, devs = Table[Module[{pp = PiRay[m, cfPM[[c, 1]], hV, -1], pm = PiRay[m, cfPM[[c, 2]], hV, -1]},
      Abs[(pp - pm)/(2 epsD) - dPi[m, c, hV]]/Abs[hV P0cf[m, hV]]], {c, 8}];
   Print["  ray m = ", m, " detoured BELOW: deviations ", sf /@ devs, tm[]];
   chk["the detour side is invisible at first order (ray " <> ToString[m] <> " detoured below: the same derivatives to 1e-10)", Max[devs] < 10^-10]]];
ctrl["the insertion of [3] replaced by that of [6]: the [3]-derivative of the first chosen ray no longer matches", Module[{dr = derivRows[[1]], alt},
   alt = hV Exp[I Pi (hV - 1) dr[[1]]] Sum[t[[2]] Exp[I Pi t[[1]] dr[[1]]/30] Gf[1 - hV, t[[1]]/30], {t, iotaB[[4]]}]/30; Abs[dr[[2, 3, 1]] - alt]/Abs[hV P0cf[dr[[1]], hV]] > 10^-3]];
MN = N[toC[M], 40];
BclX = Table[Join[{Bcl[[i, 1]]}, Bcl[[i, 2 ;; 9]] . MN], {i, Length[chosen]}];
Put[{"nu" -> nuV, "z" -> zV, "h" -> hV, "chosen" -> chosen, "clean" -> clean, "special" -> special, "iotaB" -> iotaB, "Bclosed" -> Bcl, "BclosedX" -> BclX, "derivRows" -> derivRows, "vals0" -> vals0,
   "recipe" -> "row m: {e^{i pi h m} G(-h,0)/(30 z), h e^{i pi (h-1) m} sum_n a_{c,n} e^{i pi n m/30} G(1-h, n/30)/30 for the 8 twisted sectors} in TAU-columns; BclosedX = x-columns (tau = M x); iota on C_30 from lem:E8ins",
   "note" -> "Part B for E8 (v2): rays on C_30: Lambda = mu^30 + mu^-30, branch e^{i pi h m} ((-1)^m Lambda)^h; special rays detoured along the semicircle of radius 1/25 above u = 0"},
  dataDir <> "/e8lg-rays.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
