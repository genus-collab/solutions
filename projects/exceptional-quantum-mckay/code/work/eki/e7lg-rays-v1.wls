(* [work] location block inserted by the archive builder (4 Oct 2026; see work/README.md): Global`TCWork = the nearest folder above this file that holds TCWORK-ROOT.txt (the work/ folder), Global`TCProj = its parent (the project folder), found from $InputFileName (file read by Get) or else from the first element of $ScriptCommandLine (wolframscript -file, tc-launch.wls); the laptop paths of the original are written as Global`TCWork <> "..." and Global`TCProj <> "..." (work/REWRITES.tsv).  NON-FATAL variant (fix pass, 4 Oct 2026), used because this file locates its own folder: outside a work/ tree both are set to the non-existent folder /TCWORK-ROOT-NOT-FOUND (a NOTE goes to stderr) and the file continues, as the original did on a machine without the laptop paths. *)
Module[{tcC, tcF, tcR = "", tcD, tcP, tcN}, tcC = Select[{If[StringQ[$InputFileName], $InputFileName, ""], If[ListQ[$ScriptCommandLine] && Length[$ScriptCommandLine] > 0 && StringQ[First[$ScriptCommandLine]], First[$ScriptCommandLine], ""]}, # =!= "" &]; Do[tcD = DirectoryName[ExpandFileName[tcF]]; tcN = 0; While[tcR === "" && StringQ[tcD] && tcD =!= "" && tcN++ < 200, If[FileExistsQ[FileNameJoin[{tcD, "TCWORK-ROOT.txt"}]], tcR = tcD, tcP = ParentDirectory[tcD]; tcD = If[tcP === tcD, "", tcP]]]; If[tcR =!= "", Break[]], {tcF, tcC}]; Which[tcR =!= "", Global`TCWork = StringReplace[StringReplace[tcR, "\\" -> "/"], RegularExpression["/+$"] -> ""]; Global`TCProj = StringReplace[ParentDirectory[Global`TCWork], "\\" -> "/"], StringQ[Global`TCWork] && FileExistsQ[FileNameJoin[{Global`TCWork, "TCWORK-ROOT.txt"}]], Null, True, Global`TCWork = "/TCWORK-ROOT-NOT-FOUND/work"; Global`TCProj = "/TCWORK-ROOT-NOT-FOUND"; WriteString["stderr", "NOTE  [work] no TCWORK-ROOT.txt in any folder above " <> ToString[tcC] <> ": this file locates its own folder and runs outside the archived work/ tree; its former laptop paths (Global`TCWork, Global`TCProj) point to the non-existent folder /TCWORK-ROOT-NOT-FOUND\n"]]];
(* e7lg-rays.wls : Part B for E7 -- the orbifold-point Jacobian of eight ray periods on the top sheet C_12 of the E7 curve.
   The curve (eq:E7P): P(mu, Lambda; u) = P_file(lambda = -Lambda; u), u = the fundamental characters, degree 3 in Lambda, 56 in mu (data/e7lg/curveE7-raw.m).
   At the orbifold point u = W(xi) = (-2, 3, -3, 0, 1, 0, 0) (eq:E7P0): P = (mu-1)^2 (mu+1)^2 (mu^2+1)^4 prod_{k = 4, 6, 12} (1 - Lambda mu^k + mu^{2k}) up to a constant;
   C_12: Lambda = mu^12 + mu^-12.  Rays R_m = {mu = e^{i pi m/12} e^u, u real}, m = 0..23, on C_12 (Lambda = (-1)^m 2 cosh 12u), continued to tau != 0
   as the nearby root; branch Lambda^h := e^{i pi h m} ((-1)^m Lambda)^h.  Periods Pi_m = int_{R_m} Lambda^h dmu/mu.
   S1  the insertions iota_c = -(d_{tau_c} P/d_Lambda P) on C_12 exactly (d_{tau_c} = sum_i (L_W)_{ic} d_{u_i}), as Laurent polynomials sum_n a_{c,n} mu^n;
       the structure |n| = 12 (1 - 2 f_1(c)); the census of the 24 critical points mu^24 = 1 of C_12: collision (another component or a vertical line
       through (mu0, Lambda0)) or not, and the read-off 2 iota(mu0)/Lambda0 against the central characters (clean = one central character).
   S2  closed forms, with G(s, b) = Gamma((s+b)/2) Gamma((s-b)/2)/(2 Gamma(s)):
         Pi_m(0) = e^{i pi h m} G(-h, 0)/12,   d_{tau_c} Pi_m(0) = h e^{i pi (h-1) m} sum_n a_{c,n} e^{i pi n m/12} G(1-h, n/12)/12;
       the rank over the clean rays and the best-conditioned eight rays (clean ones only if they have full rank).
   S3  numerics at (nu, z) = (1, -10/7 + i/7): Pi_m(0) for all clean rays against the closed form; for the chosen eight the central differences
       in u = u(xi) +- eps L_W e_c (the O(eps^2) terms of u(tau) cancel in a central difference) against d_{tau_c} Pi_m(0).
   Writes data/e7lg-rays.m: the insertions, the census, the chosen rays, B in tau-columns (closed form) and in x-columns (tau = M x).
   PASS/FAIL, exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sf[x_] := ToString[N[x, 4], InputForm];
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
dataDir = spDir <> "/data"; pkgData = (Global`TCProj <> "/scripts/data");
args = Rest[$ScriptCommandLine];
nuV = If[Length[args] >= 1, ToExpression[args[[1]]], 1]; zV = If[Length[args] >= 2, ToExpression[args[[2]]], -10/7 + I/7]; hV = 2 nuV/zV;
Print["e7lg-rays.wls   ", DateString[], "   nu = ", nuV, ", z = ", zV, ", h = ", N[hV, 6]];
gd = Get[pkgData <> "/e7/e7-group-data.m"];
{irrNames, classNames, ages, wch, M, Minv, cyc} = {"irrNames", "classNames", "ages", "wch", "Mmat", "Minv", "cyclotomic"} /. gd;
wN = Exp[2 Pi I/48]; toC[e_] := Expand[e /. w -> wN];
Wxi = {-2, 3, -3, 0, 1, 0, 0};
LW = {{0, 0, 0, 1, 0, 0, 0}, {0, -2, 1, -1, 0, 0, 0}, {1, 1, -2, 2, 0, 0, 0}, {0, 0, 0, 0, 4, 1, -3}, {0, 1, 0, -2, 0, 0, 0}, {0, 0, 0, 0, 1, 0, 0}, {0, 0, 0, 0, -2, 0, 1}};
secN = classNames[[2 ;; 8]]; fage = ages[[2 ;; 8, 1]];
raw = Get[pkgData <> "/e7lg/curveE7-raw.m"];
PL = Expand[(raw /. u[0] -> 1) /. \[Lambda] -> -Lam /. \[Mu] -> mu];                     (* P(mu, Lambda; u), Lambda = -lambda *)
uS = Table[u[i], {i, 7}];
chk["P has degree 3 in Lambda and 56 in mu", Exponent[PL, Lam] == 3 && Exponent[PL, mu] == 56];
chk["lem:E7shift: P(mu, Lambda; u) = P(mu, 0; u with u_3 -> u_3 + Lambda) (Lambda = -lambda enters only through the marked character)",
  Expand[PL - ((PL /. Lam -> 0) /. u[3] -> u[3] + Lam)] === 0];
sub0 = Thread[uS -> Wxi];
P0 = Expand[PL /. sub0];
fac = Factor[P0];
Print["  P at the orbifold point: ", fac];
ref = (mu - 1)^2 (mu + 1)^2 (mu^2 + 1)^4 Product[1 - Lam mu^k + mu^(2 k), {k, {4, 6, 12}}];
cst = Together[P0/ref];
chk["eq:E7P0: P|_{tau=0} = const (mu-1)^2 (mu+1)^2 (mu^2+1)^4 prod_{k=4,6,12} (1 - Lambda mu^k + mu^{2k})", FreeQ[cst, mu] && FreeQ[cst, Lam] && cst =!= 0];
Print["  the constant: ", cst];

(* ============================== S1  insertions and census ============================== *)
section["S1  the insertions on C_12 and the census of its critical points"];
dPtau = Table[Expand[Sum[(D[PL, u[i]] /. sub0) LW[[i, c]], {i, 7}]], {c, 7}];
dPLam = D[P0, Lam];
LamOf[k_] := mu^k + mu^-k;
insOn[k_] := Table[Together[(-dPtau[[c]]/dPLam) /. Lam -> LamOf[k]], {c, 7}];
ins12 = insOn[12];
laurentQ[e_] := Module[{t = Together[e]}, PolynomialQ[Numerator[t], mu] && MatchQ[Denominator[t], 1 | mu^_. | _Integer | _Integer mu^_.]];
chk["on C_12 every insertion is a Laurent polynomial in mu (the cofactor divides exactly)", And @@ (laurentQ /@ ins12)];
iotaB = Table[Module[{e = Expand[ins12[[c]]]}, Select[Table[{n, Coefficient[e mu^60, mu, n + 60]}, {n, -60, 60}], #[[2]] =!= 0 &]], {c, 7}];
Do[Print["  iota_", secN[[c]], " (f1 = ", fage[[c]], ") = ", Expand[ins12[[c]]]], {c, 7}];
chk["the exponents: |n| = 12 (1 - 2 f_1(c)) in every sector with a nonzero insertion (the structure of lem:E6OP / lem:E8ins), and iota_[-1] = 1",
  And @@ Table[iotaB[[c]] === {} || Union[Abs[iotaB[[c, All, 1]]]] === {12 (1 - 2 fage[[c]])}, {c, 7}] && Expand[ins12[[1]]] === 1];
wchN = N[toC[wch], 30];
cofR = Together[P0/(1 - Lam mu^12 + mu^24)];
census = Table[Module[{m0 = Exp[I Pi m/12], L0, coll, ro, match},
    L0 = (-1)^m 2; coll = Chop[N[(cofR /. {mu -> m0, Lam -> L0}), 30], 10^-20] == 0;
    ro = Table[N[2 (ins12[[c]] /. mu -> m0)/L0, 30], {c, 7}];
    match = Select[Range[8], Max[Abs[ro - wchN[[#, 2 ;; 8]]]] < 10^-20 &];
    {m, L0, coll, If[match === {}, "none", irrNames[[First[match]]]]}], {m, 0, 23}];
Do[Print["  m = ", c[[1]], ": Lambda0 = ", c[[2]], ", collision ", c[[3]], ", read-off ", c[[4]]], {c, census}];
clean = Select[census, ! #[[3]] && #[[4]] =!= "none" &][[All, 1]];
Print["  clean rays (no collision, read-off a central character): ", clean, "  (", Length[clean], ")"];
chk["the clean points on C_12 are those of eq:E7clean on C_12 (branches 2, 2', 2''), with their images under mu -> -mu and conjugation: twelve",
  Sort[clean] === Sort[Mod[Flatten[Table[{s c, s c + 12}, {c, {1, 2, 5}}, {s, {1, -1}}]], 24]] && Sort[Union[Select[census, MemberQ[clean, #[[1]]] &][[All, 4]]]] === Sort[{"2", "2'", "2''"}]];

(* ============================== S2  closed forms and the choice of eight rays ============================== *)
section["S2  the closed forms and the choice of the eight rays"];
Gf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
P0cf[m_, h_] := Exp[I Pi h m] Gf[-h, 0]/12;
dPi[m_, c_, h_] := h Exp[I Pi (h - 1) m] Sum[t[[2]] Exp[I Pi t[[1]] m/12] Gf[1 - h, t[[1]]/12], {t, iotaB[[c]]}]/12;
Brow[m_, h_, z_] := N[Join[{P0cf[m, h]/z}, Table[dPi[m, c, h], {c, 7}]], 40];
Bclean = Table[Brow[m, hV, zV], {m, clean}];
rankClean = MatrixRank[Bclean, Tolerance -> 10^-25];
Print["  rank of the B-rows of the twelve clean rays: ", rankClean];
cand = If[rankClean == 8, clean, Range[0, 23]];
normRows[B_] := #/Norm[#] & /@ B;
best = Module[{subs = Subsets[cand, {8}], sc}, sc = Table[Module[{sv = SingularValueList[normRows[Table[Brow[m, hV, zV], {m, s}]]]}, If[Length[sv] < 8, 0, Min[sv]/Max[sv]]], {s, subs}];
   subs[[First[Ordering[sc, -1]]]]];
chosen = best;
Bcl = Table[Brow[m, hV, zV], {m, chosen}];
Print["  chosen rays ", chosen, If[SubsetQ[clean, chosen], " (all clean)", " (including special rays)"], ";  |det B| = ", sf[Abs[Det[Bcl]]], ";  condition (normalised rows) ", sf[Module[{sv = SingularValueList[normRows[Bcl]]}, Min[sv]/Max[sv]]]];
chk["the chosen eight rays give an invertible B (det != 0)", Abs[Det[Bcl]] > 10^-20];

(* ============================== S3  numerics ============================== *)
section["S3  numerics: the tau = 0 periods and the central differences"];
hp = 60; wp = 30; Umax = 6; epsD = 10^-12;
coefsAt[uv_] := Module[{Pu = Expand[PL /. Thread[uS -> uv]]}, Table[CoefficientList[Coefficient[Pu, Lam, j], mu, 57], {j, 0, 3}]];
cf0 = coefsAt[Wxi];
horner[cl_, m_] := Fold[#1 m + #2 &, 0, Reverse[cl]];
rootNear[cf_, m_, L0_] := Module[{a = Table[horner[cf[[j + 1]], m], {j, 0, 3}], L = L0, dL, it = 0},
   While[it < 40, dL = (a[[1]] + a[[2]] L + a[[3]] L^2 + a[[4]] L^3)/(a[[2]] + 2 a[[3]] L + 3 a[[4]] L^2); L = L - dL; it++; If[Abs[dL] < 10^-(hp - 8) Abs[L], Break[]]]; L];
integrand[m_, cf_, h_][uu_?NumericQ] := Module[{u1 = SetPrecision[uu, hp], mm, L},
   mm = Exp[I Pi m/12] Exp[u1]; L = rootNear[cf, mm, mm^12 + mm^-12];
   N[Exp[I Pi h m] Exp[h (Log[2 Cosh[12 u1]] + Log[(-1)^m L/(2 Cosh[12 u1])])], wp + 10]];
PiRay[m_, cf_, h_] := NIntegrate[integrand[m, cf, h][x], {x, -Umax, 0, Umax}, WorkingPrecision -> wp, PrecisionGoal -> 24, AccuracyGoal -> 40, MaxRecursion -> 30];
vals0 = Table[PiRay[m, cf0, hV], {m, clean}];
errs0 = Table[Abs[vals0[[i]]/P0cf[clean[[i]], hV] - 1], {i, Length[clean]}];
Print["  |Pi_m(0)/closed form - 1| on the clean rays: ", sf /@ errs0, tm[]];
chk["Pi_m(0) = e^{i pi h m} G(-h, 0)/12 on every clean ray to 1e-20", Max[errs0] < 10^-20];
ctrl["with the phase e^{-i pi h m} the value does not match at m = 1", Abs[vals0[[1]]/(Exp[-I Pi hV clean[[1]]] Gf[-hV, 0]/12) - 1] > 10^-3];
If[! SubsetQ[clean, chosen], Print["  NOTE: the chosen rays include special rays; their numerics need detours and are not made here"]];
numRays = Select[chosen, MemberQ[clean, #] &];
derivRows = Table[Module[{rows},
    rows = Table[Module[{cfp = coefsAt[Wxi + epsD LW[[All, c]]], cfm = coefsAt[Wxi - epsD LW[[All, c]]], pp, pm, cd},
       pp = PiRay[m, cfp, hV]; pm = PiRay[m, cfm, hV]; cd = (pp - pm)/(2 epsD);
       {cd, dPi[m, c, hV], Abs[cd - dPi[m, c, hV]]/Abs[hV P0cf[m, hV]]}], {c, 7}];
    Print["  ray m = ", m, ": |central difference - closed form|/|h Pi_m(0)| per sector ", sf /@ rows[[All, 3]], tm[]];
    {m, rows}], {m, numRays}];
chk["on the chosen clean rays the central differences equal the closed-form derivatives to 1e-10 of |h Pi_m(0)|", And @@ Flatten[Table[r[[3]] < 10^-10, {dr, derivRows}, {r, dr[[2]]}]]];
chk["non-vacuity: the closed-form derivatives are of order |h Pi_m(0)| in at least five sectors on every checked ray", And @@ Table[Count[dr[[2, All, 2]], x_ /; Abs[x] > 10^-3 Abs[hV P0cf[dr[[1]], hV]]] >= 5, {dr, derivRows}]];
ctrl["the insertion of [3] replaced by that of [6]: the [3]-derivative of the first checked ray no longer matches", Module[{dr = derivRows[[1]], alt},
   alt = hV Exp[I Pi (hV - 1) dr[[1]]] Sum[t[[2]] Exp[I Pi t[[1]] dr[[1]]/12] Gf[1 - hV, t[[1]]/12], {t, iotaB[[4]]}]/12; Abs[dr[[2, 3, 1]] - alt]/Abs[hV P0cf[dr[[1]], hV]] > 10^-3]];
MN = N[toC[M], 40];
BclX = Table[Join[{Bcl[[i, 1]]}, Bcl[[i, 2 ;; 8]] . MN], {i, Length[chosen]}];
Put[{"nu" -> nuV, "z" -> zV, "h" -> hV, "chosen" -> chosen, "clean" -> clean, "census" -> census, "iotaB" -> iotaB, "Bclosed" -> Bcl, "BclosedX" -> BclX,
   "derivRows" -> derivRows, "vals0" -> vals0,
   "recipe" -> "row m: {e^{i pi h m} G(-h,0)/(12 z), h e^{i pi (h-1) m} sum_n a_{c,n} e^{i pi n m/12} G(1-h, n/12)/12 for the 7 twisted sectors} in TAU-columns (orbifold flat coordinates); BclosedX = the x-columns (tau = M x); iota_B[c] = sum_n a_{c,n} mu^n on C_12",
   "note" -> "Part B for E7: rays on C_12: Lambda = mu^12 + mu^-12, branch e^{i pi h m} ((-1)^m Lambda)^h"},
  dataDir <> "/e7lg-rays.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
