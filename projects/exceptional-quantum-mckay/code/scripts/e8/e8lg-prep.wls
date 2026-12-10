(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* e8lg-prep.wls : the Taylor data of the E8 curve at the orbifold point to third order in the characters, as exact
   polynomials in (mu, Lambda).  P(mu, Lambda; u) = P0(mu; u - Lambda e3) and cfpt3 = 0, so at u = cfpt the power of
   Lambda is the u3-exponent of the monomial: for i, j, k in {1, 2, 4, 5, 6, 7, 8},
      D_i(mu, Lambda) = d_{u_i} P = sum_e (-Lambda)^e [dot over the rows with M3 = e of n_{I,l} M_i cvec_I / cfpt_i],
   and likewise H_{ij} (28 pairs) and C_{ijk} (84 triples) with falling-factorial weights, where cvec_I = prod_{k != 3}
   cfpt_k^{M_k} (exact integers; every cfpt_k, k != 3, is nonzero).  Derivatives involving u3 are -d_Lambda of these.
   D_i is Phase B's dPe (curveE8-op.m); it is recomputed here as a control.  Cross-checks: H_{ij}(mu, +-2) and
   C_{ijk}(mu, +-2) against e8-hess.m and e8-cubic.m (computed at the shifted points by a different weighting).
   Reads DictFileRed.bin, SolFileE8Red.bin, e8-group-data.m, curveE8-op.m, e8-hess.m, e8-cubic.m.  Writes e8-prep.m.
   Exit code 1 on failure.  About 7 minutes. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
spDir = pkgOut;
dataDir = pkgData <> "/e8"; outDir = pkgOut; proj = StringReplace[ParentDirectory[pkgRoot], "\\" -> "/"];
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
istr[e_] := ToString[e, InputForm];
gd = Get[dataDir <> "/e8-group-data.m"]; cd0 = Get[dataDir <> "/curveE8-op.m"];
hs = Get[dataDir <> "/e8-hess.m"]; cb = Get[dataDir <> "/e8-cubic.m"];
{cfpt} = {"cfpt"} /. gd; {Pe0, dPe0, dPeVars0, d} = {"Pe", "dPe", "dPeVars", "d"} /. cd0;
Hs = "H" /. hs; C3s = "C3" /. cb;
M = Partition[BinaryReadList[proj <> "/DictFileRed.bin"], 8];
nmat = Partition[BinaryReadList[proj <> "/SolFileE8Red.bin", "Integer64"], 120];
NR = Length[M]; maxExp = Max[M];
Print["[", tm[], " s] binaries read: ", NR, " rows"];
CH = 100000;
rowDot[coef_, rows_] := Total[Table[With[{rr = rows[[i ;; Min[i + CH - 1, Length[rows]]]]}, coef[[rr]] . nmat[[rr]]], {i, 1, Length[rows], CH}]];
idx = {1, 2, 4, 5, 6, 7, 8};
check["cfpt has cfpt3 = 0 and every other entry nonzero", cfpt[[3]] == 0 && And @@ (cfpt[[#]] != 0 & /@ idx)];
cpw = Table[cfpt[[i]]^e, {i, 8}, {e, 0, maxExp}];
cvec = Times @@ Table[cpw[[i]][[M[[All, i]] + 1]], {i, idx}];             (* prod_{k != 3} cfpt_k^{M_k} *)
rowsE = Table[Flatten[Position[M[[All, 3]], e]], {e, 0, d}];
check["the rows split by the u3-exponent 0..9", Total[Length /@ rowsE] == NR];
redu[j_, T_] := Sum[(-1)^l Binomial[j - l + 7, 7] T[[l + 1]], {l, 0, j}];
toPoly[T_] := Module[{rl = Table[redu[j, T], {j, 0, 120}]}, Sum[rl[[j + 1]] mu^j, {j, 0, 120}] + Sum[rl[[j + 1]] mu^(240 - j), {j, 0, 119}]];
ffact[v_, n_] := Times @@ Table[v - q, {q, 0, n - 1}];
weight[ids_] := Module[{tal = Tally[ids]}, cvec Times @@ Table[ffact[M[[All, t[[1]]]], t[[2]]]/cfpt[[t[[1]]]]^t[[2]], {t, tal}]];
(* the (mu, Lambda)-polynomial of a derivative with index list ids (no 3's): sum_e (-Lambda)^e toPoly[dot over rowsE[e]] *)
polyOf[ids_] := Module[{coef = weight[ids]}, Sum[(-Lam)^e toPoly[Prepend[rowDot[coef, rowsE[[e + 1]]], 0]], {e, 0, d}]];
(* first derivatives: control against Phase B *)
D1 = Table[{i, polyOf[{i}]}, {i, idx}];
Print["[", tm[], " s] first derivatives recomputed"];
dPiPoly[i_] := Module[{ii = Position[dPeVars0, i][[1, 1]]}, Sum[(-Lam)^e dPe0[[ii, e + 1]], {e, 0, d}]];
check["control: the recomputed first derivatives equal Phase B's dPe polynomials for all seven unmarked characters",
  And @@ Table[Expand[D1[[q, 2]] - dPiPoly[idx[[q]]]] === 0, {q, 7}]];
(* second derivatives *)
pairs = Flatten[Table[{idx[[a]], idx[[b]]}, {a, 7}, {b, a, 7}], 1];
H2 = Table[Module[{p = polyOf[pr]}, If[Mod[Position[pairs, pr][[1, 1]], 7] == 0, Print["    pair ", pr, " done   [", tm[], " s]"]]; {pr[[1]], pr[[2]], p}], {pr, pairs}];
Print["[", tm[], " s] 28 second derivatives computed"];
(* third derivatives *)
triples = Flatten[Table[{idx[[a]], idx[[b]], idx[[c]]}, {a, 7}, {b, a, 7}, {c, b, 7}], 2];
C3 = Table[Module[{p = polyOf[tr]}, If[Mod[Position[triples, tr][[1, 1]], 12] == 0, Print["    triple ", tr, " done   [", tm[], " s]"]]; {tr[[1]], tr[[2]], tr[[3]], p}], {tr, triples}];
Print["[", tm[], " s] 84 third derivatives computed"];
Clear[nmat, M, cvec, cpw];
(* accessors with the u3-derivatives as -d_Lambda *)
PLam0 = Sum[(-Lam)^e Pe0[[e + 1]], {e, 0, d}];
D1get[i_] := If[i == 3, -D[PLam0, Lam], Select[D1, #[[1]] == i &][[1, 2]]];
H2get[i_, j_] := Module[{s = Sort[{i, j}], n3, o}, n3 = Count[s, 3]; o = DeleteCases[s, 3];
   Which[n3 == 2, D[PLam0, {Lam, 2}], n3 == 1, -D[D1get[o[[1]]], Lam], True, Select[H2, #[[1]] == s[[1]] && #[[2]] == s[[2]] &][[1, 3]]]];
C3get[i_, j_, k_] := Module[{s = Sort[{i, j, k}], n3, o}, n3 = Count[s, 3]; o = DeleteCases[s, 3];
   Which[n3 == 3, -D[PLam0, {Lam, 3}], n3 == 2, D[D1get[o[[1]]], {Lam, 2}], n3 == 1, -D[H2get[o[[1]], o[[2]]], Lam], True, Select[C3, #[[1 ;; 3]] == s &][[1, 4]]]];
(* cross-checks against the shifted-point computations *)
Hsget[i_, j_, L0_] := Module[{p = Select[Hs, #[[1]] == Min[i, j] && #[[2]] == Max[i, j] &]}, p[[1, If[L0 == 2, 3, 4]]]];
Csget[i_, j_, k_, L0_] := Module[{s = Sort[{i, j, k}], p}, p = Select[C3s, #[[1 ;; 3]] == s &]; p[[1, If[L0 == 2, 4, 5]]]];
check["cross-check: H_{ij}(mu, Lambda) at Lambda = +2 and -2 equals e8-hess.m for all 36 pairs (including those with u3)",
  And @@ Flatten[Table[Expand[(H2get[i, j] /. Lam -> L0) - Hsget[i, j, L0]] === 0, {i, 8}, {j, i, 8}, {L0, {2, -2}}]]];
check["cross-check: C_{ijk}(mu, Lambda) at Lambda = +2 and -2 equals e8-cubic.m for all 120 triples (including those with u3)",
  And @@ Flatten[Table[Expand[(C3get[i, j, k] /. Lam -> L0) - Csget[i, j, k, L0]] === 0, {i, 8}, {j, i, 8}, {k, j, 8}, {L0, {2, -2}}]]];
Put[{"D1" -> D1, "H2" -> H2, "C3" -> C3, "note" -> "exact polynomials in (mu, Lam) at u = cfpt: D1 entries {i, d_{u_i}P}, H2 entries {i, j, d_{u_i}d_{u_j}P}, C3 entries {i, j, k, d^3 P}, indices in {1,2,4,5,6,7,8}; a derivative in u3 is -d_Lambda"},
  outDir <> "/e8-prep.m"];
Print["done in ", tm[], " s"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
