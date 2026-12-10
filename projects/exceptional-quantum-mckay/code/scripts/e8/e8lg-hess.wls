(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* e8lg-hess.wls : the second-order data of the E8 curve at the orbifold point, and the node identity at the 12 tacnodes.
   P(mu, Lambda; u) = P0(mu; u - Lambda e3).  At Lambda = L0 in {2, -2} the u-Hessian H^{L0}_{ij}(mu) := d_{u_i} d_{u_j} P
   at (mu, L0; cfpt) equals d_i d_j P0(mu; ustar) with u* = cfpt - L0 e3 = (1, 3, -L0, 3, -3, 3, -2, -2): an integer point, so
   d_i d_j u^M is an exact integer row weight and each H_{ij} is one exact dot with the coefficient matrix.  The two
   values of L0 differ by the sign (-1)^{M3}, so the rows are split by the parity of M3 and one dot serves both.
   Controls: the first derivatives d_i P recomputed by the same machinery must equal the Phase B derivative polynomials
   at Lambda = L0 (i != 3), and d_{u3} P must equal -d_Lambda P.
   Then, at each tacnode (mu0 = w^j, L0) of e8lg-tac.m, with r = LW.d (d the eight sector coordinates, symbolic):
   P2(pt)(d) = (1/2) sum_ij H_ij(mu0) r_i r_j is the second-order Taylor coefficient of the family at the point (the
   terms with u'' drop out because every d_{u_i}P vanishes at a collision point), and the node identity
        2 d_Lambda^2 P0(pt) * P2(pt)(d) = (d_Lambda P1(pt)(d))^2      (P1 = sum_i r_i d_{u_i}P)
   as polynomials in d over Q(zeta_120) is the framework's prediction (the fibre over mu0 has a double point at first
   order: the two x = O(tau) critical points of the tacnode model form a node).  PASS/FAIL, controls, exit code 1 on failure.
   Reads DictFileRed.bin, SolFileE8Red.bin, e8-group-data.m, curveE8-op.m, e8lg-tac.m.  Writes e8-hess.m. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
spDir = pkgOut;
dataDir = pkgData <> "/e8"; outDir = pkgOut; proj = StringReplace[ParentDirectory[pkgRoot], "\\" -> "/"];
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
istr[e_] := ToString[e, InputForm];
gd = Get[dataDir <> "/e8-group-data.m"]; cd0 = Get[dataDir <> "/curveE8-op.m"]; tacd = Get[dataDir <> "/e8lg-tac.m"];
{LW, wch, cyc, irrNames, cfpt} = {"LW", "wch", "cyclotomic", "irrNames", "cfpt"} /. gd;
{Pe0, dPe0, dPeVars0, d} = {"Pe", "dPe", "dPeVars", "d"} /. cd0;
tacnodes = "tacnodes" /. tacd;
redW[e_] := PolynomialRemainder[Expand[e], cyc, w];
M = Partition[BinaryReadList[proj <> "/DictFileRed.bin"], 8];
nmat = Partition[BinaryReadList[proj <> "/SolFileE8Red.bin", "Integer64"], 120];
NR = Length[M]; maxExp = Max[M];
Print["[", tm[], " s] binaries read: ", NR, " rows"];
CH = 100000;
rowDot[coef_, rows_] := Total[Table[With[{rr = rows[[i ;; Min[i + CH - 1, Length[rows]]]]}, coef[[rr]] . nmat[[rr]]], {i, 1, Length[rows], CH}]];
uS = ReplacePart[cfpt, 3 -> cfpt[[3]] - 2];                                (* u* for L0 = +2: (1,3,-2,3,-3,3,-2,-2) *)
check["u* = cfpt - 2 e3 has no zero entry (so the derivative weights are base/(u*_i u*_j))", And @@ (uS[[#]] != 0 & /@ Range[8])];
pw = Table[uS[[i]]^e, {i, 8}, {e, 0, maxExp}];
base = Times @@ Table[pw[[i]][[M[[All, i]] + 1]], {i, 8}];                 (* u*^M, exact integers *)
rows0 = Flatten[Position[Mod[M[[All, 3]], 2], 0]]; rows1 = Flatten[Position[Mod[M[[All, 3]], 2], 1]];
check["the rows split by the parity of the u3-exponent", Length[rows0] + Length[rows1] == NR];
Print["  rows with even / odd u3-exponent: ", Length[rows0], " / ", Length[rows1], "   [", tm[], " s]"];
(* one dot, both signs: u3 -> -u3 multiplies u^M by (-1)^M3 and a derivative of order m in u3 by a further (-1)^m,
   so T^+ = even + odd and T^- = (-1)^m (even - odd) *)
twoDots[coef_, m_] := Module[{te = rowDot[coef, rows0], to = rowDot[coef, rows1]}, {te + to, (-1)^m (te - to)}];
redu[j_, T_] := Sum[(-1)^l Binomial[j - l + 7, 7] T[[l + 1]], {l, 0, j}];
toPoly[T_] := Module[{rl = Table[redu[j, T], {j, 0, 120}]}, Sum[rl[[j + 1]] mu^j, {j, 0, 120}] + Sum[rl[[j + 1]] mu^(240 - j), {j, 0, 119}]];
(* ---- controls: first derivatives ---- *)
PL[L0_] := Sum[(-L0)^e Pe0[[e + 1]], {e, 0, d}];
dPL[L0_] := Sum[-e (-L0)^(e - 1) Pe0[[e + 1]], {e, 1, d}];                (* d_Lambda P at Lambda = L0 *)
d2PL[L0_] := Sum[e (e - 1) (-L0)^(e - 2) Pe0[[e + 1]], {e, 2, d}];        (* d_Lambda^2 P at Lambda = L0 *)
dPiL[i_, L0_] := Module[{ii = Position[dPeVars0, i][[1, 1]]}, Sum[(-L0)^e dPe0[[ii, e + 1]], {e, 0, d}]];   (* d_{u_i} P at L0, i != 3 *)
dPiLL[i_, L0_] := Module[{ii = Position[dPeVars0, i][[1, 1]]}, Sum[-e (-L0)^(e - 1) dPe0[[ii, e + 1]], {e, 1, d}]];   (* d_Lambda d_{u_i} P at L0 *)
D1 = Table[Module[{coef = M[[All, i]] base/uS[[i]], tp, tmn},
    {tp, tmn} = twoDots[coef, If[i == 3, 1, 0]];
    Print["    first derivative i = ", i, " done   [", tm[], " s]"];
    {toPoly[Prepend[tp, 0]], toPoly[Prepend[tmn, 0]]}], {i, 8}];
check["control: the first derivatives d_{u_i}P recomputed at u* equal the Phase B derivative polynomials at Lambda = +2 and -2 (i != 3)",
  And @@ Flatten[Table[Expand[D1[[i, 1]] - dPiL[i, 2]] === 0 && Expand[D1[[i, 2]] - dPiL[i, -2]] === 0, {i, {1, 2, 4, 5, 6, 7, 8}}]]];
check["control: d_{u3}P recomputed at u* equals -d_Lambda P at Lambda = +2 and -2 (the shift convention)",
  Expand[D1[[3, 1]] + dPL[2]] === 0 && Expand[D1[[3, 2]] + dPL[-2]] === 0];
(* ---- the Hessian ---- *)
pairs = Flatten[Table[{i, j}, {i, 8}, {j, i, 8}], 1];
H = Table[Module[{i = p[[1]], j = p[[2]], coef, tp, tmn},
    coef = If[i == j, M[[All, i]] (M[[All, i]] - 1) base/uS[[i]]^2, M[[All, i]] M[[All, j]] base/(uS[[i]] uS[[j]])];
    {tp, tmn} = twoDots[coef, Count[{i, j}, 3]];
    Print["    Hessian (", i, ",", j, ") done   [", tm[], " s]"];
    {i, j, toPoly[Prepend[tp, 0]], toPoly[Prepend[tmn, 0]]}], {p, pairs}];
Clear[nmat, M, base, coef, pw];
Print["[", tm[], " s] Hessian computed; binaries released"];
Hget[i_, j_, s_] := Module[{p = Select[H, #[[1]] == Min[i, j] && #[[2]] == Max[i, j] &]}, p[[1, If[s == 2, 3, 4]]]];
check["control: the (3,3) Hessian entry equals d_Lambda^2 P at Lambda = +2 and -2", Expand[Hget[3, 3, 2] - d2PL[2]] === 0 && Expand[Hget[3, 3, -2] - d2PL[-2]] === 0];
check["control: the (3,i) Hessian entries equal -d_Lambda d_{u_i} P at Lambda = +2 and -2 (i != 3)",
  And @@ Flatten[Table[Expand[Hget[3, i, 2] + dPiLL[i, 2]] === 0 && Expand[Hget[3, i, -2] + dPiLL[i, -2]] === 0, {i, {1, 2, 4, 5, 6, 7, 8}}]]];
Put[{"H" -> H, "note" -> "entries {i, j, H^{+2}_{ij}(mu), H^{-2}_{ij}(mu)}: d_{u_i} d_{u_j} P(mu, Lambda; cfpt) at Lambda = +2 and -2, exact integer polynomials in mu", "D1" -> D1, "uStar" -> uS},
  outDir <> "/e8-hess.m"];
Print["[", tm[], " s] written: e8-hess.m"];
(* ---- the node identity at the 12 tacnodes ---- *)
atW[poly_, j_] := Module[{cl = CoefficientList[poly, mu]}, redW[Sum[cl[[k + 1]] w^Mod[k j, 120], {k, 0, Length[cl] - 1}]]];
dv = Array[dd, 8]; rv = LW . dv;                                            (* r = LW.d, symbolic in the eight sector coordinates *)
P1L[j_, L0_] := Sum[rv[[i]] atW[If[i == 3, -d2PL[L0], dPiLL[i, L0]], j], {i, 8}];   (* d_Lambda P1 at the point, linear in d *)
P2pt[j_, L0_] := (1/2) Sum[rv[[i]] rv[[jj]] atW[Hget[i, jj, L0], j], {i, 8}, {jj, 8}];
nodeOK = {};
Do[Module[{j = t[[1]], L0 = t[[2]], lhs, rhs, diff, cl},
   lhs = 2 atW[d2PL[L0], j] P2pt[j, L0]; rhs = P1L[j, L0]^2;
   diff = Expand[lhs - rhs]; cl = CoefficientList[diff, dv] // Flatten;
   cl = Select[cl, # =!= 0 &]; cl = redW /@ cl;
   AppendTo[nodeOK, {j, L0, And @@ (# === 0 & /@ cl)}];
   Print["    tacnode j=", j, " L0=", istr[L0], ":  2 P0_LL P2 - (P1_L)^2 = 0 as a form in d: ", nodeOK[[-1, 3]], "   [", tm[], " s]"]],
  {t, tacnodes}];
check["the node identity 2 d_Lambda^2 P0(pt) P2(pt) = (d_Lambda P1(pt))^2 holds as an identity of quadratic forms in d at all 12 tacnodes", And @@ nodeOK[[All, 3]]];
check["the identity is non-vacuous: both sides are nonzero forms at every tacnode",
  And @@ Table[Module[{j = t[[1]], L0 = t[[2]]}, redW[P1L[j, L0] /. dd[k_] :> k] =!= 0], {t, tacnodes}]];
(* control: a perturbed Hessian entry (7,7) breaks the identity at the first tacnode *)
check["control: adding 1 to the (7,7) Hessian entry breaks the identity at the first tacnode",
  Module[{j = tacnodes[[1, 1]], L0 = tacnodes[[1, 2]], lhs, rhs, cl},
   lhs = 2 atW[d2PL[L0], j] (P2pt[j, L0] + rv[[7]]^2/2); rhs = P1L[j, L0]^2;
   cl = Select[Flatten[CoefficientList[Expand[lhs - rhs], dv]], # =!= 0 &]; cl = redW /@ cl; ! (And @@ (# === 0 & /@ cl))]];
Print["done in ", tm[], " s"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
