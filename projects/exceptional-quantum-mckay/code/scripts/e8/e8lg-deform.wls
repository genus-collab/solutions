(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* e8lg-deform.wls : the deformed E8 curve at a nearby rational point of the character space, and the branch map.
   u = cfpt + t r with r = LW . d (d a rational direction in the eight twisted sectors), t = 1/TINV: this is the point
   tau = t d + O(t^2), so the critical values of Lambda near a collision point (mu0, Lambda0) are
        Lambda_alpha = Lambda0 + t w^(alpha).d + O(t^2),
   one per branch alpha emerging there (and every critical point of Lambda near +-2 has a canonical critical value).
   The curve at u is computed EXACTLY from the binaries in one integer pass: with u_i = N_i/D and u3 -> u3 - Lambda
   (E7 convention Lambda = -lambda), (u3 - Lambda)^m = sum_e C(m, e) u3^(m-e) (-Lambda)^e, and the rows are grouped by
   total degree and by e, so that every inner sum is an integer dot product with the coefficient matrix.
   Then, at 60 digits, Newton on {P = 0, d_mu P = 0} from a ring of starting points around each of the 75 collision
   points and the 16 clean points; the slopes (Lambda - Lambda0)/t are matched to the nine values w^(alpha).d.
   Reads DictFileRed.bin, SolFileE8Red.bin, e8-group-data.m, e8lg-op.m.  PASS/FAIL; exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
spDir = pkgOut;
dataDir = pkgData <> "/e8"; outDir = pkgOut; proj = StringReplace[ParentDirectory[pkgRoot], "\\" -> "/"];
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
istr[e_] := ToString[e, InputForm];
args = Rest[$ScriptCommandLine];
TINV = If[Length[args] >= 1, ToExpression[args[[1]]], 10000];
dvec = If[Length[args] >= 2, ToExpression[args[[2]]], {1, 2, -1, 3, 1, -2, 2, 1}];
PREC = 100;
gd = Get[dataDir <> "/e8-group-data.m"]; od = Get[dataDir <> "/e8lg-op.m"];
{LW, wch, cyc, irrNames, cfpt} = {"LW", "wch", "cyclotomic", "irrNames", "cfpt"} /. gd;
{critTable, compData} = {"critTable", "compData"} /. od;
r = 9; toC[e_] := N[e /. w -> Exp[2 Pi I/120], PREC];
wd = Table[toC[Sum[wch[[a, c + 1]] dvec[[c]], {c, 8}]], {a, r}];      (* w^(alpha).d, the expected slopes *)
Print["direction d = ", dvec, ";  t = 1/", TINV, ";  slopes w^(alpha).d = ", N[wd, 6]];
gaps = Sort[DeleteCases[Flatten[Table[Abs[wd[[a]] - wd[[b]]], {a, r}, {b, a + 1, r}]], 0]];
check["the nine slopes w^(alpha).d are pairwise distinct (minimal gap printed)", Length[DeleteDuplicates[Round[wd, 10^-20]]] == 9];
Print["  minimal gap between slopes: ", N[First[gaps], 6], ";  second-order effects are of relative size ~ t = ", N[1/TINV]];
rvec = LW . dvec;
check["r = LW.d is an integer vector", And @@ (IntegerQ /@ rvec)];
Print["  r = LW.d = ", rvec];
Nvec = TINV cfpt + rvec; DEN = TINV;                                    (* u_i = N_i/D *)

(* ---- the curve at u, exactly ---- *)
M = Partition[BinaryReadList[proj <> "/DictFileRed.bin"], 8];
nmat = Partition[BinaryReadList[proj <> "/SolFileE8Red.bin", "Integer64"], 120];
NR = Length[M]; maxExp = Max[M]; d = Max[M[[All, 3]]];
Print["[", tm[], " s] binaries read: ", NR, " rows, lambda-degree ", d];
degTot = Total /@ M;
pw = Table[Nvec[[i]]^e, {i, 8}, {e, 0, maxExp}];
base = Times @@ Table[pw[[i]][[M[[All, i]] + 1]], {i, {1, 2, 4, 5, 6, 7, 8}}];   (* prod_{i != 3} N_i^{M_i} *)
CH = 100000;
(* dot of a coefficient vector with the coefficient matrix restricted to a list of rows (chunked) *)
rowDot[coef_, rows_] := Total[Table[With[{rr = rows[[i ;; Min[i + CH - 1, Length[rows]]]]}, coef[[rr]] . nmat[[rr]]], {i, 1, Length[rows], CH}]];
degRows = Table[Flatten[Position[degTot, dg]], {dg, 0, Max[degTot]}];   (* rows by total degree *)
(* T_{l,e} = sum over rows with M3 >= e of n_{I,l} C(M3, e) N3^(M3 - e) base_I / D^(|M| - e); grouped by |M| *)
TE = Table[Module[{coef, tot = ConstantArray[0, 120], rows},
    coef = base Binomial[M[[All, 3]], e] pw[[3]][[Clip[M[[All, 3]] - e, {0, maxExp}] + 1]] UnitStep[M[[All, 3]] - e];
    Do[rows = Select[degRows[[dg + 1]], M[[#, 3]] >= e &]; If[rows =!= {}, tot += rowDot[coef, rows]/DEN^(dg - e)], {dg, e, Max[degTot]}];
    Print["    e = ", e, " done   [", tm[], " s]"];
    Prepend[tot, If[e == 0, 1, 0]]], {e, 0, d}];
Print["[", tm[], " s] T_{l,e} computed exactly"];
redu[j_, T_] := Sum[(-1)^l Binomial[j - l + 7, 7] T[[l + 1]], {l, 0, j}];
toPoly[T_] := Module[{rl = Table[redu[j, T], {j, 0, 120}]}, Sum[rl[[j + 1]] mu^j, {j, 0, 120}] + Sum[rl[[j + 1]] mu^(240 - j), {j, 0, 119}]];
PeT = Table[toPoly[TE[[e + 1]]], {e, 0, d}];
PLam = Sum[(-Lam)^e PeT[[e + 1]], {e, 0, d}];                          (* the curve at u, exact rational coefficients *)
check["the curve at u has the same lambda-degree 9 and mu-degree 240, and is palindromic in mu", Exponent[PLam, Lam] == 9 && Exponent[PLam, mu] == 240 &&
   And @@ Flatten[Table[Coefficient[PeT[[e + 1]], mu, j] == Coefficient[PeT[[e + 1]], mu, 240 - j], {e, 0, d}, {j, 0, 120}]]];
cd0 = Get[dataDir <> "/curveE8-op.m"]; {Pe0, dPe0, dPeVars0} = {"Pe", "dPe", "dPeVars"} /. cd0;
PLam0 = Sum[(-Lam)^e Pe0[[e + 1]], {e, 0, d}];
dPu0 = Table[0, {8}]; Do[dPu0[[dPeVars0[[ii]]]] = Sum[(-Lam)^e dPe0[[ii, e + 1]], {e, 0, d}], {ii, 7}]; dPu0[[3]] = -D[PLam0, Lam];
lin1 = Expand[Sum[rvec[[i]] dPu0[[i]], {i, 8}]/TINV];                    (* the first-order prediction t sum_i r_i dP/du_i *)
resid = Expand[PLam - PLam0 - lin1];
ratioRes = Max[Abs[N[Flatten[CoefficientList[resid, {Lam, mu}]]]]]/Max[Abs[N[Flatten[CoefficientList[lin1, {Lam, mu}]]]]];
Print["  |P(u) - P(cfpt) - t sum r_i dP/du_i| / |t sum r_i dP/du_i| (max coefficients) = ", N[ratioRes, 4], "  (t = ", N[1/TINV], ")"];
check["the exact pass agrees with the first-order prediction from the Phase B derivatives: the residual is O(t^2), below 100 t relative to the linear term", ratioRes < 100/TINV];
check["control: without the linear term the difference P(u) - P(cfpt) is NOT below that bound (the check is non-vacuous)",
  Max[Abs[N[Flatten[CoefficientList[Expand[PLam - PLam0], {Lam, mu}]]]]]/Max[Abs[N[Flatten[CoefficientList[lin1, {Lam, mu}]]]]] > 100/TINV];
Clear[nmat, M, base, degTot, degRows, pw, coef];
Print["[", tm[], " s] curve assembled; binaries released"];

(* ---- numerics ---- *)
PN = N[PLam, PREC];
(* coefficient arrays (rows = powers of Lambda, columns = powers of mu) and Horner evaluation *)
cfl[expr_] := N[PadRight[CoefficientList[Expand[expr], {Lam, mu}], {10, 241}], PREC];   (* rows: Lambda^0..9, columns: mu^0..240 *)
cP = cfl[PLam]; cPm = cfl[D[PLam, mu]]; cPL = cfl[D[PLam, Lam]]; cPmm = cfl[D[PLam, {mu, 2}]]; cPmL = cfl[D[D[PLam, mu], Lam]];
check["the five coefficient arrays are rectangular 10 x 241 numeric arrays", And @@ (Dimensions[#] === {10, 241} && ArrayQ[#, 2, NumberQ] & /@ {cP, cPm, cPL, cPmm, cPmL})];
evC[cf_, m_, L_] := Module[{mp = NestList[# m &, 1, 240]}, Fold[#1 L + #2 &, 0, Reverse[cf . mp]]];
check["Horner evaluation agrees with direct substitution at a random point", Module[{m1 = N[7/10 + 2 I/5, PREC], L1 = N[3/2, PREC]}, Abs[evC[cP, m1, L1] - N[PLam /. {mu -> m1, Lam -> L1}, PREC]] < 10^-30 Max[1, Abs[evC[cP, m1, L1]]]]];
ev[expr_, m_, L_] := expr /. {mu -> m, Lam -> L};                     (* used only for NSolve in Lambda at fixed mu *)
newton[m0_, L0_] := Module[{m = m0, L = L0, F, J, dx, it = 0},
  While[it < 60,
   F = {evC[cP, m, L], evC[cPm, m, L]}; J = {{evC[cPm, m, L], evC[cPL, m, L]}, {evC[cPmm, m, L], evC[cPmL, m, L]}};
   If[! (VectorQ[F, NumberQ] && MatrixQ[J, NumberQ]), Return[$Failed]];
   dx = Quiet[LinearSolve[J, -F]];
   If[! VectorQ[dx, NumberQ] || Length[dx] != 2, Return[$Failed]];       (* singular Jacobian: LinearSolve returns unevaluated *)
   m += dx[[1]]; L += dx[[2]]; it++;
   If[Abs[m] > 10 || Abs[L] > 10, Return[$Failed]];
   If[Norm[dx] < 10^-30 (1 + Abs[m] + Abs[L]), Return[{m, L}]]];
  $Failed];
w120 = N[Exp[2 Pi I/120], PREC];
tt = 1/TINV; sq = Sqrt[N[tt, PREC]];
pts = DeleteDuplicates[Table[{"j" /. c, "L0" /. c, "kind" /. c}, {c, critTable}], #1[[1]] == #2[[1]] && #1[[2]] == #2[[2]] &];
Print["  ", Length[pts], " distinct points (j, Lambda0)"];
RADS = {0.5, 1.5, 4} sq; NANG = 8; TOL = First[gaps]/4; RMAX = 8 sq; LMAX = 1/2;
results = {};
Do[Module[{j = p[[1]], L0 = N[toC[p[[2]]], PREC], m0, starts, found = {}, slopes, labels, ms, shs},
   m0 = w120^j;
   (* the sheets through the point, from Phase D: {k, s, q, multiplicity}; starting Lambda = the sheet value at mu_start,
      with offsets +-5t on doubled sheets, plus Lambda0 and Lambda0 +- 3t for critical points off the sheets *)
   shs = DeleteDuplicates[Table[With[{sh = "sheet" /. c}, {sh[[2]], sh[[3]], If[IntegerQ[sh[[2]]], 1, 2], "mult" /. compData[[sh[[1]]]]}], {c, Select[critTable, ("j" /. #) == j && ("L0" /. #) == p[[2]] &]}]];
   starts = Flatten[Table[Module[{ph2 = rr Exp[I ph], ms1, nu1, Ls},
       ms1 = m0 Exp[ph2]; nu1 = w120^(j/2) Exp[ph2/2];
       Ls = Join[Flatten[Table[With[{Lsh = If[sh[[3]] == 1, sh[[2]] (ms1^sh[[1]] + ms1^(-sh[[1]])), sh[[2]] (nu1^(2 sh[[1]]) + nu1^(-2 sh[[1]]))]}, If[sh[[4]] >= 2, {Lsh, Lsh + 5 tt, Lsh - 5 tt}, {Lsh}]], {sh, shs}]], {L0, L0 + 3 tt, L0 - 3 tt}];
       Table[{ms1, Lv}, {Lv, Ls}]], {rr, RADS}, {ph, 0, 2 Pi - 2 Pi/NANG, 2 Pi/NANG}], 2];
   Do[Module[{sol = newton[st[[1]], st[[2]]]}, If[sol =!= $Failed && Abs[sol[[1]] - m0] < RMAX && Abs[sol[[2]] - L0] < LMAX && ! AnyTrue[found, Abs[#[[1]] - sol[[1]]] < 10^-20 &], AppendTo[found, sol]]], {st, starts}];
   slopes = Table[(f[[2]] - L0)/tt, {f, found}];
   labels = Table[Module[{dist = Abs[wd - s], k}, k = Ordering[dist, 1][[1]]; {If[dist[[k]] < TOL, irrNames[[k]], "?"], N[dist[[k]], 4]}], {s, slopes}];
   ms = Count[critTable, c_ /; ("j" /. c) == j && ("L0" /. c) == p[[2]]];
   AppendTo[results, <|"j" -> j, "L0" -> p[[2]], "kind" -> p[[3]], "sheets" -> ms, "n" -> Length[found], "labels" -> labels, "mu" -> Table[N[(f[[1]] - m0)/(m0 sq), 4], {f, found}], "slopes" -> N[slopes, 8]|>];
   ClearSystemCache[];
   Print["    j=", j, " L0=", istr[p[[2]]], " ", p[[3]], " sheets=", ms, ":  ", Length[found], " critical points;  branches ", labels, "   [", tm[], " s; ", Round[MemoryInUse[]/2^20], " MB]"]],
  {p, pts}];
Print["[", tm[], " s] all points searched"];
check["at every point off the vertical lines every critical point found has a slope within a quarter of the minimal gap of one of the nine values w^(alpha).d", And @@ Table[AllTrue[s["labels"], #[[1]] =!= "?" &], {s, Select[results, #["kind"] =!= "vertical line" &]}]];
simple = Select[results, #["kind"] === "simple" &];
check["at the 16 clean points exactly one critical point is found and its branch is 2 or 2' as in Phase D", And @@ Table[s["n"] == 1 && MemberQ[{"2", "2'"}, s["labels"][[1, 1]]], {s, simple}]];
p1 = Select[results, #["j"] == 0 && #["L0"] == 2 &]; p2 = Select[results, #["j"] == 0 && #["L0"] == -2 &];
Print["  at (1, 2): ", If[p1 =!= {}, p1[[1]]["labels"][[All, 1]], "-"], ";  at (1, -2): ", If[p2 =!= {}, p2[[1]]["labels"][[All, 1]], "-"]];
check["the exact first-order assignments at mu = 1 are among the branches found there: {1, 3, 3', 4', 5} at (1, 2) and {2, 2', 4, 6} at (1, -2)",
  p1 =!= {} && p2 =!= {} && SubsetQ[p1[[1]]["labels"][[All, 1]], {"1", "3", "3'", "4'", "5"}] && SubsetQ[p2[[1]]["labels"][[All, 1]], {"2", "2'", "4", "6"}]];
Print["  numbers of critical points found versus sheets (with multiplicity), by kind: ", Tally[Table[{s["kind"], s["sheets"], s["n"]}, {s, results}]]];
Print["  branch map (branch: points {j, Lambda0, kind, sheets, n} where it occurs):"];
Do[Module[{where = Select[results, MemberQ[#["labels"][[All, 1]], nm] &]}, Print["    ", nm, ": ", Length[where], " points;  ", istr[Table[{s["j"], s["L0"], s["kind"], s["sheets"], s["n"]}, {s, where}]]]], {nm, irrNames}];
two = Select[results, #["sheets"] == 2 && #["kind"] === "node" &];
Print["  the tacnodes of two simple sheets: ", Table[{s["j"], s["L0"], s["n"], s["labels"][[All, 1]]}, {s, two}]];
Put[{"d" -> dvec, "TINV" -> TINV, "results" -> Normal /@ results, "note" -> "critical points of Lambda on the curve at u = cfpt + t LW.d near each collision point; labels = nearest branch by slope and the distance; mu = (mu - mu0)/(mu0 sqrt t)"}, outDir <> "/e8lg-deform-" <> ToString[TINV] <> ".m"];
Print["done in ", tm[], " s"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
