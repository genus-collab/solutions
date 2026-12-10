(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* e8lg-cubic.wls : the third-order u-derivatives of the E8 curve at the orbifold point.
   C^{L0}_{ijk}(mu) := d_{u_i} d_{u_j} d_{u_k} P(mu, Lambda; cfpt) at Lambda = L0 in {2, -2}, i <= j <= k, equals the third
   derivative of P0(mu; u) at ustar = cfpt - L0 e3 = (1, 3, -L0, 3, -3, 3, -2, -2), an integer point: exact integer row
   weights (falling factorials of the exponents times ustar^M over the powers of ustar_i), one exact dot per triple with
   the rows split by the parity of the u3-exponent (u3 -> -u3 multiplies u^M by (-1)^M3 and an m-th u3-derivative by
   (-1)^m).  120 dots.  Controls: C_{333} = -d_Lambda^3 P and C_{33i} = d_Lambda^2 d_{u_i} P at both L0, against the
   Phase B polynomials; C_{3ij} is symmetric by construction.  These are the inputs of the weight-3 inner model at the
   doubled-tangency points (q01 = d_Lambda P2(pt) = -(1/2) sum_ij C_{3ij} r_i r_j, and the cubic form P3(pt)).
   Reads DictFileRed.bin, SolFileE8Red.bin, e8-group-data.m, curveE8-op.m.  Writes e8-cubic.m.  Exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
spDir = pkgOut;
dataDir = pkgData <> "/e8"; outDir = pkgOut; proj = StringReplace[ParentDirectory[pkgRoot], "\\" -> "/"];
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
istr[e_] := ToString[e, InputForm];
gd = Get[dataDir <> "/e8-group-data.m"]; cd0 = Get[dataDir <> "/curveE8-op.m"];
{cfpt} = {"cfpt"} /. gd;
{Pe0, dPe0, dPeVars0, d} = {"Pe", "dPe", "dPeVars", "d"} /. cd0;
M = Partition[BinaryReadList[proj <> "/DictFileRed.bin"], 8];
nmat = Partition[BinaryReadList[proj <> "/SolFileE8Red.bin", "Integer64"], 120];
NR = Length[M]; maxExp = Max[M];
Print["[", tm[], " s] binaries read: ", NR, " rows"];
CH = 100000;
rowDot[coef_, rows_] := Total[Table[With[{rr = rows[[i ;; Min[i + CH - 1, Length[rows]]]]}, coef[[rr]] . nmat[[rr]]], {i, 1, Length[rows], CH}]];
uS = ReplacePart[cfpt, 3 -> cfpt[[3]] - 2];                                (* ustar for L0 = +2 *)
check["ustar = cfpt - 2 e3 has no zero entry", And @@ (uS[[#]] != 0 & /@ Range[8])];
pw = Table[uS[[i]]^e, {i, 8}, {e, 0, maxExp}];
base = Times @@ Table[pw[[i]][[M[[All, i]] + 1]], {i, 8}];
rows0 = Flatten[Position[Mod[M[[All, 3]], 2], 0]]; rows1 = Flatten[Position[Mod[M[[All, 3]], 2], 1]];
twoDots[coef_, m_] := Module[{te = rowDot[coef, rows0], to = rowDot[coef, rows1]}, {te + to, (-1)^m (te - to)}];
redu[j_, T_] := Sum[(-1)^l Binomial[j - l + 7, 7] T[[l + 1]], {l, 0, j}];
toPoly[T_] := Module[{rl = Table[redu[j, T], {j, 0, 120}]}, Sum[rl[[j + 1]] mu^j, {j, 0, 120}] + Sum[rl[[j + 1]] mu^(240 - j), {j, 0, 119}]];
(* the row weight of d_i d_j d_k u^M: for each distinct index a with multiplicity n_a, the falling factorial M_a (M_a - 1) ... / ustar_a^{n_a} *)
ffact[v_, n_] := Times @@ Table[v - q, {q, 0, n - 1}];
weight[tri_] := Module[{tal = Tally[tri]}, base Times @@ Table[ffact[M[[All, t[[1]]]], t[[2]]]/uS[[t[[1]]]]^t[[2]], {t, tal}]];
triples = Flatten[Table[{i, j, k}, {i, 8}, {j, i, 8}, {k, j, 8}], 2];
Print["  ", Length[triples], " triples   [", tm[], " s]"];
C3 = Table[Module[{tp, tmn},
    {tp, tmn} = twoDots[weight[t], Count[t, 3]];
    If[Mod[Position[triples, t][[1, 1]], 10] == 0, Print["    triple ", t, " done   [", tm[], " s]"]];
    {t[[1]], t[[2]], t[[3]], toPoly[Prepend[tp, 0]], toPoly[Prepend[tmn, 0]]}], {t, triples}];
Clear[nmat, M, base, pw];
Print["[", tm[], " s] third derivatives computed; binaries released"];
Cget[i_, j_, k_, s_] := Module[{t = Sort[{i, j, k}], p}, p = Select[C3, #[[1 ;; 3]] == t &]; p[[1, If[s == 2, 4, 5]]]];
d3PL[L0_] := Sum[-e (e - 1) (e - 2) (-L0)^(e - 3) Pe0[[e + 1]], {e, 3, d}];                     (* d_Lambda^3 P at L0 *)
dPiLL2[i_, L0_] := Module[{ii = Position[dPeVars0, i][[1, 1]]}, Sum[e (e - 1) (-L0)^(e - 2) dPe0[[ii, e + 1]], {e, 2, d}]];   (* d_Lambda^2 d_{u_i} P at L0 *)
check["control: C_{333} = -d_Lambda^3 P at Lambda = +2 and -2", Expand[Cget[3, 3, 3, 2] + d3PL[2]] === 0 && Expand[Cget[3, 3, 3, -2] + d3PL[-2]] === 0];
check["control: C_{33i} = d_Lambda^2 d_{u_i} P at Lambda = +2 and -2 (i != 3)",
  And @@ Flatten[Table[Expand[Cget[3, 3, i, 2] - dPiLL2[i, 2]] === 0 && Expand[Cget[3, 3, i, -2] - dPiLL2[i, -2]] === 0, {i, {1, 2, 4, 5, 6, 7, 8}}]]];
(* the polynomials are palindromic by construction (toPoly places r_j at mu^j and mu^(240-j)); their independent
   cross-check is e8lg-prepchk.wls against the (mu, Lambda)-polynomials of e8lg-prep.wls *)
Put[{"C3" -> C3, "note" -> "entries {i, j, k, C^{+2}_{ijk}(mu), C^{-2}_{ijk}(mu)}, i <= j <= k: d_{u_i} d_{u_j} d_{u_k} P(mu, Lambda; cfpt) at Lambda = +2 and -2, exact integer polynomials in mu", "uStar" -> uS},
  outDir <> "/e8-cubic.m"];
Print["done in ", tm[], " s"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
