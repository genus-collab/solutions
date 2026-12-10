(* [work] location block inserted by the archive builder (4 Oct 2026; see work/README.md): Global`TCWork = the nearest folder above this file that holds TCWORK-ROOT.txt (the work/ folder), Global`TCProj = its parent (the project folder), found from $InputFileName (file read by Get) or else from the first element of $ScriptCommandLine (wolframscript -file, tc-launch.wls); the laptop paths of the original are written as Global`TCWork <> "..." and Global`TCProj <> "..." (work/REWRITES.tsv).  NON-FATAL variant (fix pass, 4 Oct 2026), used because this file locates its own folder: outside a work/ tree both are set to the non-existent folder /TCWORK-ROOT-NOT-FOUND (a NOTE goes to stderr) and the file continues, as the original did on a machine without the laptop paths. *)
Module[{tcC, tcF, tcR = "", tcD, tcP, tcN}, tcC = Select[{If[StringQ[$InputFileName], $InputFileName, ""], If[ListQ[$ScriptCommandLine] && Length[$ScriptCommandLine] > 0 && StringQ[First[$ScriptCommandLine]], First[$ScriptCommandLine], ""]}, # =!= "" &]; Do[tcD = DirectoryName[ExpandFileName[tcF]]; tcN = 0; While[tcR === "" && StringQ[tcD] && tcD =!= "" && tcN++ < 200, If[FileExistsQ[FileNameJoin[{tcD, "TCWORK-ROOT.txt"}]], tcR = tcD, tcP = ParentDirectory[tcD]; tcD = If[tcP === tcD, "", tcP]]]; If[tcR =!= "", Break[]], {tcF, tcC}]; Which[tcR =!= "", Global`TCWork = StringReplace[StringReplace[tcR, "\\" -> "/"], RegularExpression["/+$"] -> ""]; Global`TCProj = StringReplace[ParentDirectory[Global`TCWork], "\\" -> "/"], StringQ[Global`TCWork] && FileExistsQ[FileNameJoin[{Global`TCWork, "TCWORK-ROOT.txt"}]], Null, True, Global`TCWork = "/TCWORK-ROOT-NOT-FOUND/work"; Global`TCProj = "/TCWORK-ROOT-NOT-FOUND"; WriteString["stderr", "NOTE  [work] no TCWORK-ROOT.txt in any folder above " <> ToString[tcC] <> ": this file locates its own folder and runs outside the archived work/ tree; its former laptop paths (Global`TCWork, Global`TCProj) point to the non-existent folder /TCWORK-ROOT-NOT-FOUND\n"]]];
(* e7lg-rays.wls (v2) : Part B for E7 -- the orbifold-point Jacobian of eight ray periods on the rational components of the E7 curve.
   The curve (eq:E7P): P(mu, Lambda; u) = P_file(lambda = -Lambda; u), degree 3 in Lambda, 56 in mu (data/e7lg/curveE7-raw.m); lem:E7shift in the form
   P(mu, Lambda; u) = P(mu, 0; u_3 -> u_3 - Lambda).  At the orbifold point u = W(xi) = (-2, 3, -3, 0, 1, 0, 0) (eq:E7P0):
   P = (mu-1)^2 (mu+1)^2 (mu^2+1)^4 prod_{k = 4, 6, 12} C_k,  C_k: Lambda = mu^k + mu^-k.
   RAYS: R_{k,m} = {mu = e^{i pi m/k} e^u, u real} on C_k (Lambda = (-1)^m 2 cosh ku), k in {4, 6, 12}, m = 0..2k-1, continued to tau != 0 as the nearby
   root; branch Lambda^h := e^{i pi h m} ((-1)^m Lambda)^h.  At a special point (u = 0 a collision of C_k with another component or a vertical line)
   the ray is detoured along the semicircle |u| = r_k = 6/(5k) above u = 0 (the zeros of Lambda_{C_k} nearest to u = 0 are at u = +-i pi/(2k),
   outside: k r_k = 6/5 < pi/2, so the tau = 0 integrand h Lambda^{h-1} iota is analytic inside and the closed forms are unchanged).
   WHY SEVERAL COMPONENTS (found in run 1, log e7lg-rays-v1-partial.log): on C_12 the insertion iota_[4'] vanishes identically, so no ray on C_12 has
   a [4']-derivative; and a CLEAN ray's row of B is its value times a vector fixed by its branch (master identity), so clean rays span only as many
   directions as branches.  The eight rays are chosen greedily (best smallest singular value of the normalised rows) among all rays of C_4, C_6, C_12.
   S1  the insertions on the three components (Laurent polynomials, |n| = k (1 - 2 f_1(c))), the census of the critical points mu^{2k} = 1 of each
       component (collision or not, read-off);  S2 closed forms and the choice;  S3 numerics: Pi(0) against the closed form and central differences
       in u = W(xi) +- eps L_W e_c for the chosen rays (the O(eps^2) terms of u(tau) cancel), both detour sides on one special ray.
   Writes data/e7lg-rays.m.  PASS/FAIL, exit code 1 on failure. *)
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
{irrNames, classNames, ages, wch, M} = {"irrNames", "classNames", "ages", "wch", "Mmat"} /. gd;
wN = Exp[2 Pi I/48]; toC[e_] := Expand[e /. w -> wN];
Wxi = {-2, 3, -3, 0, 1, 0, 0};
LW = {{0, 0, 0, 1, 0, 0, 0}, {0, -2, 1, -1, 0, 0, 0}, {1, 1, -2, 2, 0, 0, 0}, {0, 0, 0, 0, 4, 1, -3}, {0, 1, 0, -2, 0, 0, 0}, {0, 0, 0, 0, 1, 0, 0}, {0, 0, 0, 0, -2, 0, 1}};
secN = classNames[[2 ;; 8]]; fage = ages[[2 ;; 8, 1]];
raw = Get[pkgData <> "/e7lg/curveE7-raw.m"];
PL = Expand[(raw /. u[0] -> 1) /. \[Lambda] -> -Lam /. \[Mu] -> mu];
uS = Table[u[i], {i, 7}];
chk["P has degree 3 in Lambda and 56 in mu", Exponent[PL, Lam] == 3 && Exponent[PL, mu] == 56];
chk["lem:E7shift: P(mu, Lambda; u) = P(mu, 0; u_3 -> u_3 - Lambda)", Expand[PL - ((PL /. Lam -> 0) /. u[3] -> u[3] - Lam)] === 0];
ctrl["the opposite shift u_3 -> u_3 + Lambda does not reproduce P", Expand[PL - ((PL /. Lam -> 0) /. u[3] -> u[3] + Lam)] =!= 0];
sub0 = Thread[uS -> Wxi];
P0 = Expand[PL /. sub0];
ref = (mu - 1)^2 (mu + 1)^2 (mu^2 + 1)^4 Product[1 - Lam mu^k + mu^(2 k), {k, {4, 6, 12}}];
chk["eq:E7P0: P|_{tau=0} = (mu-1)^2 (mu+1)^2 (mu^2+1)^4 prod_{k=4,6,12} (1 - Lambda mu^k + mu^{2k}) exactly", Expand[P0 - ref] === 0];
ks = {4, 6, 12};

(* ============================== S1  insertions and census ============================== *)
section["S1  the insertions on C_4, C_6, C_12 and the census of their critical points"];
dPtau = Table[Expand[Sum[(D[PL, u[i]] /. sub0) LW[[i, c]], {i, 7}]], {c, 7}];
dPLam = D[P0, Lam];
laurentQ[e_] := Module[{t = Together[e]}, PolynomialQ[Numerator[t], mu] && MatchQ[Denominator[t], 1 | mu^_. | _Integer | _Integer mu^_.]];
ins = Association[Table[k -> Table[Together[(-dPtau[[c]]/dPLam) /. Lam -> mu^k + mu^-k], {c, 7}], {k, ks}]];
iotaB = Association[Table[k -> Table[Module[{e = Expand[ins[k][[c]]]}, Select[Table[{n, Coefficient[e mu^60, mu, n + 60]}, {n, -60, 60}], #[[2]] =!= 0 &]], {c, 7}], {k, ks}]];
Do[Print["  C_", k, ": ", Table[secN[[c]] -> Expand[ins[k][[c]]], {c, 7}]], {k, ks}];
chk["on every component every insertion is a Laurent polynomial, iota_[-1] = 1, and the exponents are |n| = k (1 - 2 f_1(c)) where nonzero",
  And @@ Flatten[Table[laurentQ[ins[k][[c]]] && (iotaB[k][[c]] === {} || Union[Abs[iotaB[k][[c, All, 1]]]] === {k (1 - 2 fage[[c]])}), {k, ks}, {c, 7}]] &&
   And @@ Table[Expand[ins[k][[1]]] === 1, {k, ks}]];
zeroSec = Table[k -> secN[[Select[Range[7], iotaB[k][[#]] === {} &]]], {k, ks}];
Print["  sectors with a vanishing insertion: ", zeroSec];
chk["the [4']-insertion vanishes on C_12 (the reason why rays on C_12 alone cannot give a basis)", iotaB[12][[7]] === {}];
wchN = N[toC[wch], 30];
census = Association[Table[k -> Table[Module[{m0 = Exp[I Pi m/k], L0 = (-1)^m 2, cof, coll, ro, match},
      cof = Together[P0/(1 - Lam mu^k + mu^(2 k))]; coll = Chop[N[cof /. {mu -> m0, Lam -> L0}, 40], 10^-25] == 0;
      ro = Table[N[2 (ins[k][[c]] /. mu -> m0)/L0, 30], {c, 7}];
      match = Select[Range[8], Max[Abs[ro - wchN[[#, 2 ;; 8]]]] < 10^-20 &];
      {m, coll, If[match === {}, "none", irrNames[[First[match]]]]}], {m, 0, 2 k - 1}], {k, ks}]];
Do[Print["  C_", k, ": clean ", Select[census[k], ! #[[2]] &][[All, {1, 3}]], ";  special (collision) m = ", Select[census[k], #[[2]] &][[All, 1]]], {k, ks}];
chk["the clean points agree with eq:E7clean: on C_12 branches 2, 2', 2'' (twelve points), on C_6 branch 4",
  Sort[Union[Select[census[12], ! #[[2]] &][[All, 3]]]] === Sort[{"2", "2'", "2''"}] && Length[Select[census[12], ! #[[2]] &]] == 12 && Union[Select[census[6], ! #[[2]] &][[All, 3]]] === {"4"}];

(* ============================== S2  closed forms and the choice ============================== *)
section["S2  closed forms and the choice of eight rays among the rays of C_4, C_6, C_12"];
Gf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
P0cf[k_, m_, h_] := Exp[I Pi h m] Gf[-h, 0]/k;
dPi[k_, m_, c_, h_] := h Exp[I Pi (h - 1) m] Sum[t[[2]] Exp[I Pi t[[1]] m/k] Gf[1 - h, t[[1]]/k], {t, iotaB[k][[c]]}]/k;
Brow[k_, m_, h_, z_] := N[Join[{P0cf[k, m, h]/z}, Table[dPi[k, m, c, h], {c, 7}]], 40];
cands = Flatten[Table[{k, m}, {k, ks}, {m, 0, 2 k - 1}], 1];
rowN = Association[Table[r -> N[Brow[r[[1]], r[[2]], hV, zV]], {r, cands}]];
Print["  rank of all rows: C_12 alone ", MatrixRank[Table[rowN[{12, m}], {m, 0, 23}], Tolerance -> 10^-10], ", C_6 alone ", MatrixRank[Table[rowN[{6, m}], {m, 0, 11}], Tolerance -> 10^-10],
  ", C_4 alone ", MatrixRank[Table[rowN[{4, m}], {m, 0, 7}], Tolerance -> 10^-10], ", all ", MatrixRank[Values[rowN], Tolerance -> 10^-10]];
Print["  rank of the clean rows of C_12: ", MatrixRank[Table[rowN[{12, c[[1]]}], {c, Select[census[12], ! #[[2]] &]}], Tolerance -> 10^-10], " (= the number of branches read off there)"];
normRow[v_] := v/Norm[v];
chosen = Module[{sel = {}, rest = cands, best}, Do[best = First[MaximalBy[rest, Module[{sv = SingularValueList[normRow /@ Table[rowN[r], {r, Append[sel, #]}]]}, If[Length[sv] < Length[sel] + 1, 0, Min[sv]]] &]];
    AppendTo[sel, best]; rest = DeleteCases[rest, best], {8}]; sel];
Bcl = Table[Brow[r[[1]], r[[2]], hV, zV], {r, chosen}];
isSpecial[r_] := census[r[[1]]][[r[[2]] + 1, 2]];
Print["  chosen rays {k, m}: ", chosen, ";  special (detoured): ", Select[chosen, isSpecial], ";  condition ", sf[Module[{sv = SingularValueList[normRow /@ N[Bcl]]}, Min[sv]/Max[sv]]], ";  |det B| = ", sf[Abs[Det[Bcl]]]];
chk["the chosen eight rays give an invertible B", Abs[Det[Bcl]] > 10^-20 && MatrixRank[normRow /@ N[Bcl], Tolerance -> 10^-10] == 8];

(* ============================== S3  numerics ============================== *)
section["S3  numerics"];
hp = 60; wp = 30; epsD = 10^-12;
coefsAt[uv_] := Module[{Pu = Expand[PL /. Thread[uS -> uv]]}, Table[CoefficientList[Coefficient[Pu, Lam, j], mu, 57], {j, 0, 3}]];
horner[cl_, m_] := Fold[#1 m + #2 &, 0, Reverse[cl]];
rootNear[cf_, m_, L0_] := Module[{a = Table[horner[cf[[j + 1]], m], {j, 0, 3}], L = L0, dL, it = 0},
   While[it < 40, dL = (a[[1]] + a[[2]] L + a[[3]] L^2 + a[[4]] L^3)/(a[[2]] + 2 a[[3]] L + 3 a[[4]] L^2); L = L - dL; it++; If[Abs[dL] < 10^-(hp - 8) Abs[L], Break[]]]; L];
lgk[k_, u_] := If[Re[u] <= 0, -k u + Log[1 + Exp[2 k u]], k u + Log[1 + Exp[-2 k u]]];
integrand[k_, m_, cf_, h_][uu_?NumericQ] := Module[{u1 = SetPrecision[uu, hp], mm, L},
   mm = Exp[I Pi m/k] Exp[u1]; L = rootNear[cf, mm, mm^k + mm^-k];
   N[Exp[I Pi h m] Exp[h (lgk[k, u1] + Log[(-1)^m L/(2 Cosh[k u1])])], wp + 10]];
opts = {WorkingPrecision -> wp, PrecisionGoal -> 24, AccuracyGoal -> 40, MaxRecursion -> 30};
PiRay[{k_, m_}, cf_, h_, side_: 1] := Module[{f = integrand[k, m, cf, h], U = Ceiling[100/(13/10 k)], r = 6/(5 k)},
   If[! census[k][[m + 1, 2]], NIntegrate[f[x], {x, -U, 0, U}, Evaluate[Sequence @@ opts]],
    NIntegrate[f[x], {x, -U, -r}, Evaluate[Sequence @@ opts]] + NIntegrate[f[x], {x, r, U}, Evaluate[Sequence @@ opts]]
     + NIntegrate[f[r Exp[I side ph]] I side r Exp[I side ph], {ph, Pi, 0}, Evaluate[Sequence @@ opts]]]];
cf0 = coefsAt[Wxi];
vals0 = Table[PiRay[r, cf0, hV], {r, chosen}];
errs0 = Table[Abs[vals0[[i]]/P0cf[chosen[[i, 1]], chosen[[i, 2]], hV] - 1], {i, 8}];
Print["  |Pi(0)/closed form - 1| on the chosen rays: ", sf /@ errs0, tm[]];
chk["Pi_{k,m}(0) = e^{i pi h m} G(-h, 0)/k on the eight chosen rays (detoured ones included) to 1e-20", Max[errs0] < 10^-20];
cfPM = Table[{coefsAt[Wxi + epsD LW[[All, c]]], coefsAt[Wxi - epsD LW[[All, c]]]}, {c, 7}];
derivRows = Table[Module[{rows},
    rows = Table[Module[{pp = PiRay[r, cfPM[[c, 1]], hV], pm = PiRay[r, cfPM[[c, 2]], hV], cd}, cd = (pp - pm)/(2 epsD);
       {cd, dPi[r[[1]], r[[2]], c, hV], Abs[cd - dPi[r[[1]], r[[2]], c, hV]]/Abs[hV P0cf[r[[1]], r[[2]], hV]]}], {c, 7}];
    Print["  ray ", r, If[isSpecial[r], " (detoured)", ""], ": |central difference - closed form|/|h Pi(0)| ", sf /@ rows[[All, 3]], tm[]];
    {r, rows}], {r, chosen}];
chk["the central differences equal the closed-form derivatives on all eight rays to 1e-10 of |h Pi(0)|", And @@ Flatten[Table[x[[3]] < 10^-10, {dr, derivRows}, {x, dr[[2]]}]]];
chk["non-vacuity: every sector has a derivative of order |h Pi(0)| on at least one chosen ray", And @@ Table[Max[Table[Abs[dr[[2, c, 2]]]/Abs[hV P0cf[dr[[1, 1]], dr[[1, 2]], hV]], {dr, derivRows}]] > 10^-3, {c, 7}]];
spec = Select[chosen, isSpecial];
If[spec =!= {}, Module[{r = First[spec], devs}, devs = Table[Module[{pp = PiRay[r, cfPM[[c, 1]], hV, -1], pm = PiRay[r, cfPM[[c, 2]], hV, -1]},
      Abs[(pp - pm)/(2 epsD) - dPi[r[[1]], r[[2]], c, hV]]/Abs[hV P0cf[r[[1]], r[[2]], hV]]], {c, 7}];
   Print["  ray ", r, " detoured BELOW: deviations ", sf /@ devs, tm[]];
   chk["the detour side is invisible at first order (the ray " <> ToString[r] <> " detoured below gives the same derivatives to 1e-10)", Max[devs] < 10^-10]]];
ctrl["the [3]-insertion replaced by the [6]-insertion: the [3]-derivative of the first chosen ray no longer matches", Module[{dr = derivRows[[1]], r = derivRows[[1, 1]], alt},
   alt = hV Exp[I Pi (hV - 1) r[[2]]] Sum[t[[2]] Exp[I Pi t[[1]] r[[2]]/r[[1]]] Gf[1 - hV, t[[1]]/r[[1]]], {t, iotaB[r[[1]]][[4]]}]/r[[1]];
   Abs[dr[[2, 3, 1]] - alt]/Abs[hV P0cf[r[[1]], r[[2]], hV]] > 10^-3]];
MN = N[toC[M], 40];
BclX = Table[Join[{Bcl[[i, 1]]}, Bcl[[i, 2 ;; 8]] . MN], {i, 8}];
Put[{"nu" -> nuV, "z" -> zV, "h" -> hV, "chosen" -> chosen, "census" -> Normal[census], "iotaB" -> Normal[iotaB], "Bclosed" -> Bcl, "BclosedX" -> BclX, "derivRows" -> derivRows, "vals0" -> vals0,
   "recipe" -> "row {k, m}: {e^{i pi h m} G(-h,0)/(k z), h e^{i pi (h-1) m} sum_n a^(k)_{c,n} e^{i pi n m/k} G(1-h, n/k)/k for the 7 twisted sectors} in TAU-columns; BclosedX = x-columns (tau = M x); iotaB[k][[c]] = {{n, a}}",
   "note" -> "Part B for E7 (v2): rays R_{k,m} = {e^{i pi m/k} e^u} on C_k (k = 4, 6, 12), branch e^{i pi h m} ((-1)^m Lambda)^h, special rays detoured above along |u| = 6/(5k)"},
  dataDir <> "/e7lg-rays.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
