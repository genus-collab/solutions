#!/usr/bin/env wolframscript
(* hg-op.wls GROUP -- the orbifold end of the higher-genus argument for GROUP in {e6, e7, e8}:
     O1  the closed form of B (eq:E6IBfact, E7IBfact, E8IBfact): B = Gamma(-hbar)^-1 D_q D_k Xi G, and for E7, E8 the stored
         OP-side matrix (B Gamma_X)/F of the K-side record equals D_q D_k Xi diag(4q/(q^2 - chi_V(c) q + 1)) entry by entry
         (so B_kc Gamma(-hbar)/(Gamma(rho+f1) Gamma(rho+f2)) is a constant times q^(m_k), exactly); for E6, B from the formula
         is compared numerically with the shipped "Bclosed" of e6lg-rays.m at its z.
     O2  the reflection identities that turn B Gamma_X into F times a rational function of q (eq:E6IOPside): symbolic.
     O3  leading monomials (consistency with TypeDCRC lem:rcal_nonabelian, not part of the proof): with P := R(q)^-1 D_q D_k Xi,
         for every thimble b the lowest power of q in the row P_b is the sheet k_0(b) of hg-stokes, and the coefficients
         v_b(c) of q^k_0(b) satisfy v_b(c) |C(gamma_c)| / chi_b(gamma_c) = const (twisted c) and v_b(0) |G|/dim b = -const
         (the untwisted column: its elementary factor is 1/rho = -2/hbar relative to the twisted ones).  Both character
         conventions chi_b(gamma_c) and chi_b(gamma_c^-1) are tried and the consistent one is recorded.
     O4  (e7) the typed R(q) equals the certified e7-R.m.
   Controls: two irreps of equal dimension swapped in R (O3 fails); the labelling-A exchange of rays (E6: rows 1, 2, 4, 5);
   a wrong age in Gamma_X (O1 fails); Delta for Delta^-1 is excluded by hg-tails.
   Run:  bash scripts/run-wl-tc.sh 1200 work/hg/scripts/hg-op.wls e6 > work/hg/logs/hg-op-e6.log 2>&1                  *)

Get[FileNameJoin[{DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "hg-lib.wl"}]];
grp = If[Length[$ScriptCommandLine] >= 2, $ScriptCommandLine[[2]], "e6"];
If[! MemberQ[{"e6", "e7", "e8"}, grp], Print["FAIL  usage: hg-op.wls e6|e7|e8"]; Exit[2]];
Print["hg-op.wls ", grp, "   ", DateString[]];

(* ---- inputs ---- *)
gRel = "data/" <> grp <> "/" <> grp <> "-group-data.m"; gd = hgGet[gRel]; Print["  input ", gRel, "  sha256 ", hgSha[gRel]];
Rfile = hgDataFile["hg-R.m"]; Rdata = Get[Rfile]; Rd = grp /. Rdata;
Print["  input ", Rfile, "  sha256 ", IntegerString[FileHash[Rfile, "SHA256"], 16, 64]];
kRel = <|"e6" -> "e6-iritani/data/e6i/data/e6lg-rays.m", "e7" -> "e7-iritani/data/route2e7/lr7m6/m6-K/data/K.m",
         "e8" -> "e8-iritani/data/route2e8/lr8m6/m6-K/data/K.m"|>[grp];
kd = hgGet[kRel]; Print["  input ", kRel, "  sha256 ", hgSha[kRel]];
ages = "ages" /. gd; chi = "chi" /. gd; dims = "dims" /. gd; clSize = "clSize" /. gd; centOrd = "centOrd" /. gd;
invClass = "invClass" /. gd; irrNames = "irrNames" /. gd; classNames = "classNames" /. gd; Gord = Total[clSize];
cyc = "cyclotomic" /. gd;
nz = First[Select[Range[2, 240], Expand[Cyclotomic[#, w] - cyc] === 0 &], 0];
If[nz == 0, Print["FAIL  cyclotomic polynomial of the group data not recognised: ", cyc]; Exit[2]];
wz = Exp[2 Pi I/nz];
Print["  |G| = ", Gord, ", classes ", classNames, ", irreps ", irrNames, ", w = exp(2 pi i/", nz, ")"];
chk["the character table is square over the cyclotomic field and chi(1) = dims", Dimensions[chi] == {Length[irrNames], Length[classNames]} && chi[[All, 1]] == dims];
chiN = N[chi /. w -> wz, 60];   (* the characters as 60-digit numbers (exact inputs); the field arithmetic below is exact in Q(w) *)
near0[x_] := Abs[x] < 10^-30;    (* on 60-digit numbers only *)
conjW[p_] := PolynomialMod[Expand[p /. w -> w^(nz - 1)], cyc];      (* complex conjugation in Q(w): w -> w^-1, exact *)
chk["orthogonality: sum_c |C_c| chi_b(c) chi_b'(c)^* = |G| delta, exactly in Q(w) = Q(zeta_" <> ToString[nz] <> ") (PolynomialMod by the cyclotomic polynomial)",
  And @@ Flatten[Table[PolynomialMod[Expand[Sum[clSize[[c]] chi[[b, c]] conjW[chi[[bb, c]]], {c, Length[classNames]}] - Gord KroneckerDelta[b, bb]], cyc] === 0, {b, Length[irrNames]}, {bb, Length[irrNames]}]]];

(* ---- the data of B: D_q, D_k, Xi ---- *)
Which[
 grp == "e6",
   rowExp = Range[0, 6]; Dk = ConstantArray[1/12, 7];
   omg = Exp[2 Pi I/3]; eps = Exp[Pi I/3];
   wk[k_] := {(-1)^k, 6 Cos[Pi k/2], -2 omg^k, -2 omg^(-k), -2 eps^k, -2 eps^(-k)};     (* eq:E6Iwk: order [-1],[4],[3],[3'],[6],[6'] *)
   Xi = Table[Prepend[-wk[k], 1], {k, 0, 6}];
   Print["  Xi (E6, from eq:E6Iwk) = ", Xi // Simplify],
 grp == "e7",
   rays = "rays" /. kd; rowExp = rays[[All, 2]]; Dk = 1/(2 rays[[All, 1]]);
   Xi = Map[Prepend[-#, 1] &, ("XiPrime" /. kd)[[All, 2 ;;]]];     (* XiPrime rows = w^{[k,m]} with the leading 1 *)
   chk["e7: the first column of XiPrime is 1 (w_0 = 1)", ("XiPrime" /. kd)[[All, 1]] == ConstantArray[1, 8]],
 grp == "e8",
   rowExp = "raysM" /. kd; Dk = ConstantArray[1/60, 9]; Xi = "Xi" /. kd];
nr = Length[rowExp]; nc = Length[classNames];
chk["Xi is square, constant (free of q, hbar) and invertible", Dimensions[Xi] == {nr, nc} && FreeQ[Xi, q] && FreeQ[Xi, nu] && Simplify[Det[Xi]] =!= 0];
Print["  det Xi = ", Simplify[Det[Xi]], ";  rows carry q^m with m = ", rowExp, ";  D_k = ", Dk];
Dq = DiagonalMatrix[q^rowExp];
f1 = ages[[All, 1]]; f2 = ages[[All, 2]];
GX[c_] := If[c == 1, Gamma[1 + hb/2]^2, Gamma[f1[[c]] + hb/2] Gamma[f2[[c]] + hb/2]/z];                 (* Gamma_X, eq:E6IGammaX *)
Gc[c_]  := If[c == 1, Gamma[-hb/2]^2/z, Gamma[f1[[c]] - hb/2] Gamma[f2[[c]] - hb/2]];                    (* G of eq:E6IBfact *)
Bmat = Table[Dk[[k]] q^rowExp[[k]] Xi[[k, c]] Gc[c]/Gamma[-hb], {k, nr}, {c, nc}];
chiV[c_] := 2 Cos[2 Pi f1[[c]]];
FF = Pi^2/(z Gamma[-hb]);

(* ============================== O1 / O2 ============================== *)
section["O1/O2  the structure of B and of B Gamma_X"];
chk["Gamma(a) Gamma(1 - a) = pi/sin(pi a) (the reflection used in eq:E6IOPside), symbolic", FullSimplify[Gamma[a] Gamma[1 - a] - Pi/Sin[Pi a]] === 0];
chk["sin(pi(f + hbar/2)) sin(pi(f - hbar/2)) = (q^2 - chi_V q + 1)/(4q) with chi_V = 2 cos(2 pi f), q = e^{i pi hbar}, symbolic in f",
  FullSimplify[TrigToExp[Sin[Pi (f + hb/2)] Sin[Pi (f - hb/2)]] - (Exp[2 I Pi hb] - 2 Cos[2 Pi f] Exp[I Pi hb] + 1)/(4 Exp[I Pi hb])] === 0];
(* (B Gamma_X)_{kc}/F: twisted c, with f2 = 1 - f1: Gamma(f1 - h/2)Gamma(1 - f1 + h/2) Gamma(1 - f1 - h/2)Gamma(f1 + h/2) = pi^2/(sin(pi(f1 - h/2)) sin(pi(f1 + h/2)))
   = pi^2 4q/(q^2 - chi_V q + 1);  untwisted: Gamma(-h/2)^2 Gamma(1 + h/2)^2 = pi^2/sin^2(pi h/2) = -pi^2 4q/(q - 1)^2 (the opposite sign at f = 0) *)
sig[c_] := If[c == 1, -4 q/(q - 1)^2, 4 q/(q^2 - chiV[c] q + 1)];
BGXoverF[k_, c_] := Dk[[k]] q^rowExp[[k]] Xi[[k, c]] sig[c];
qz = Exp[I Pi hb];
gammaPairs = {Gamma[x_]^2 Gamma[y_]^2 /; Simplify[x + y - 1] === 0 :> (Pi/Sin[Pi x])^2,     (* the untwisted column: Gamma(-h/2)^2 Gamma(1+h/2)^2 *)
              Gamma[x_] Gamma[y_] /; Simplify[x + y - 1] === 0 :> Pi/Sin[Pi x]};
tgtTrig[c_] := If[c == 1, 1/Sin[Pi hb/2]^2, 1/(Sin[Pi (f1[[c]] - hb/2)] Sin[Pi (f2[[c]] - hb/2)])];
nzXi = Position[Map[Simplify[#] =!= 0 &, Xi, {2}], True];
Print["  ", Length[nzXi], " of ", nr nc, " entries of Xi are nonzero (B vanishes where Xi does: the zeros of the characters at the rays)"];
chk["(B Gamma_X)_kc/(F D_k q^m_k Xi_kc) reduces by the two reflection pairs, exactly, to 1/(sin(pi(f1 - hbar/2)) sin(pi(f2 - hbar/2))) (untwisted: 1/sin^2(pi hbar/2)) on the nonzero entries: no Gamma function is left",
  And @@ Table[Module[{k = p[[1]], c = p[[2]], r, r2}, r = Bmat[[k, c]] GX[c]/FF/(Dk[[k]] q^rowExp[[k]] Xi[[k, c]]);
     r2 = r //. gammaPairs; FreeQ[r2, Gamma] && Simplify[r2 - tgtTrig[c]] === 0], {p, nzXi}]];
chk["sin(pi(f2 - hbar/2)) = sin(pi(f1 + hbar/2)) for f2 = 1 - f1, and 1/sin^2(pi hbar/2) = -4q/(q - 1)^2 at q = e^{i pi hbar} (symbolic)",
  And @@ Table[FullSimplify[TrigExpand[Sin[Pi (f2[[c]] - hb/2)] - Sin[Pi (f1[[c]] + hb/2)]]] === 0, {c, 2, nc}] &&
  FullSimplify[TrigToExp[1/Sin[Pi t]^2] - (-4 Exp[2 I Pi t]/(Exp[2 I Pi t] - 1)^2)] === 0];
chk["hence (B Gamma_X)/F = D_q D_k Xi diag(sigma_c), sigma_c = 4q/(q^2 - chi_V(c) q + 1) twisted, sigma_0 = -4q/(q-1)^2 (eq:E6IOPside): every entry rational in q over Q(w)",
  And @@ Flatten[Map[(# === 0 || laurentQ[#, q] || PolynomialQ[Numerator[Together[#]], q]) &, Table[BGXoverF[k, c], {k, nr}, {c, nc}], {2}]]];
If[grp =!= "e6",
  OPs = "OPside" /. kd; chiVk = "chiV" /. kd;
  chk[grp <> ": chi_V(c) of the K-side record = 2 cos(2 pi f1(c)) from the ages", And @@ Table[Simplify[chiVk[[c]] - chiV[c]] == 0, {c, nc}]];
  chk[grp <> ": the stored OP-side matrix (B Gamma_X)/F equals D_q D_k Xi diag(sigma_c) in all " <> ToString[nr nc] <> " entries (exact)",
    And @@ Flatten[Table[Simplify[OPs[[k, c]] - BGXoverF[k, c]] === 0, {k, nr}, {c, nc}]]];
  monoOK = Table[Module[{e = Together[OPs[[k, c]]/sig[c]]}, If[Simplify[Xi[[k, c]]] === 0, Simplify[OPs[[k, c]]] === 0,
       laurentQ[e, q] && Equal @@ expRange[e, q] && expRange[e, q][[1]] == rowExp[[k]] && Simplify[lowCoef[e, q] - Dk[[k]] Xi[[k, c]]] === 0]], {k, nr}, {c, nc}];
  If[! (And @@ Flatten[monoOK]), Print["   failing (k, c): ", Position[monoOK, False], "  e.g. ", With[{p = First[Position[monoOK, False]]}, {Together[OPs[[p[[1]], p[[2]]]]/sig[p[[2]]]], Dk[[p[[1]]]] Xi[[p[[1]], p[[2]]]]}]]];
  chk[grp <> ": so B_kc Gamma(-hbar)/(Gamma(rho + f1) Gamma(rho + f2)) = D_k Xi_kc q^(m_k), a constant times one monomial, for every entry",
    And @@ Flatten[monoOK]]];
If[grp === "e6",
  Module[{Bc = "Bclosed" /. kd, z0 = "z" /. kd, nu0 = "nu" /. kd, h0 = "h" /. kd, Mm = ("Mmat" /. gd) /. w -> wz, Bn, Bf, BfM, err},
    chk["e6: the stored h of e6lg-rays.m is 2 nu/z at its (nu, z)", Simplify[h0 - 2 nu0/z0] === 0];
    (* Bclosed holds the 1-jets in the orbifold coordinates x, tau = M x (the recipe of the file): columns c >= 2 of B times M_{cg} *)
    Bf = Bmat /. q -> Exp[I Pi hb] /. {nu -> nu0, z -> z0};
    BfM = Join[Bf[[All, {1}]], Bf[[All, 2 ;;]] . Mm, 2];
    Bn = N[Bc, 38]; BfM = N[BfM, 38];
    err = Max[Abs[Flatten[Bn - BfM]]]/Max[Abs[Flatten[Bn]]];
    Print["  e6: Bclosed of e6lg-rays.m at nu = ", nu0, ", z = ", z0, ", in the x-coordinates (tau = M x): max relative difference from B.diag(1, M) = ", ScientificForm[N[err, 3]], " (the file's entries carry about 38 digits)"];
    chk["e6: B from eq:E6IBfact, transported to the x-coordinates by M of eq:Mdict, agrees with the shipped Bclosed of e6lg-rays.m at its z to 10^-25 (relative, all 49 entries)", err < 10^-25]]];
ctrl["a wrong age (f1 -> f1 + 1/12) in Gamma_X leaves Gamma functions in (B Gamma_X)/F (O1 fails)",
  Module[{c = 2, r}, r = Bmat[[1, c]] (Gamma[f1[[c]] + 1/12 + hb/2] Gamma[f2[[c]] - 1/12 + hb/2]/z)/FF/(BGXoverF[1, c] /. q -> qz);
    ! FreeQ[r //. gammaPairs, Gamma]]];

(* ============================== O3 ============================== *)
section["O3  leading monomials of R(q)^-1 D_q D_k Xi against the non-abelian lemma (consistency, not part of the proof)"];
R = "R" /. Rd; cols = "cols" /. Rd;
chk["the thimble labels of R(q) are the irreps of the group data (as sets)", Sort[cols] == Sort[irrNames]];
bOf = Table[Position[irrNames, cols[[b]]][[1, 1]], {b, Length[cols]}];     (* thimble b -> irrep index *)
Rinv = Inverse[R];
P = Simplify[Rinv . Dq . DiagonalMatrix[Dk] . Xi];
chk["P = R^-1 D_q D_k Xi has Laurent-polynomial entries in q (over Q(w))", And @@ Flatten[Map[(# === 0 || laurentQ[#, q]) &, P, {2}]]];
sheet = Table[Module[{rows = Select[Range[nr], R[[#, b]] =!= 0 &]}, First[DeleteDuplicates[Table[rowExp[[r]] - Exponent[R[[r, b]], q], {r, rows}]]]], {b, Length[cols]}];
mB = Table[Min[Table[If[P[[b, c]] === 0, Infinity, expRange[P[[b, c]], q][[1]]], {c, nc}]], {b, Length[cols]}];
chk["for every thimble b the lowest power of q in its row of P is its sheet k_0(b) of R(q)", mB == sheet];
Print["  sheets k_0(b) = ", Thread[cols -> sheet], ";  lowest powers in P = ", mB];
v = Table[If[P[[b, c]] === 0, 0, Module[{e = Together[P[[b, c]]], lo}, lo = expRange[e, q][[1]]; If[lo == mB[[b]], lowCoef[e, q], 0]]], {b, Length[cols]}, {c, nc}];
v = N[Simplify[v], 60];
(* the ratios kappa are algebraic numbers in Q(w): compared as 60-digit numbers from exact inputs, tolerance 10^-30 *)
constQ[l_] := Module[{s = Select[l, # =!= "0/0" &]}, Length[s] > 0 && ! MemberQ[s, "NONZERO/0"] && And @@ (near0[# - First[s]] & /@ s)];
kapRow[vv_, b_, conv_] := Table[Module[{ch = If[conv == 1, chiN[[bOf[[b]], c]], chiN[[bOf[[b]], invClass[[c]]]]]},
   If[near0[ch], If[near0[vv[[c]]], "0/0", "NONZERO/0"], vv[[c]] centOrd[[c]]/ch]], {c, 2, nc}];
kap0[vv_, b_] := vv[[1]] Gord/dims[[bOf[[b]]]];
fmt[x_] := If[StringQ[x], x, ToString[N[x, 8]]];
res = Table[Module[{k1 = kapRow[v[[b]], b, 1], k2 = kapRow[v[[b]], b, 2], k0 = kap0[v[[b]], b], ok1, ok2, c1, c2},
    ok1 = constQ[k1]; ok2 = constQ[k2];
    c1 = If[ok1, First[Select[k1, # =!= "0/0" &]], None]; c2 = If[ok2, First[Select[k2, # =!= "0/0" &]], None];
    Print["   b = ", cols[[b]], ":  kappa (chi_b(c)) = ", fmt /@ k1, "  -> ", If[ok1, "constant " <> fmt[c1], "not constant"],
          ";  kappa (chi_b(c^-1)) -> ", If[ok2, "constant " <> fmt[c2], "not constant"], ";  untwisted kappa_0 = ", fmt[k0]];
    {ok1, ok2, c1, c2, k0}], {b, Length[cols]}];
conv1 = And @@ res[[All, 1]]; conv2 = And @@ res[[All, 2]];
chk["O3 twisted columns: v_b(c) |C(gamma_c)| / chi_b(gamma_c^(+-1)) is constant in c for every b, for one character convention uniformly",
  conv1 || conv2];
useConv = If[conv1, 1, If[conv2, 2, 0]];
Print["  consistent convention: ", Switch[useConv, 1, "chi_b(gamma_c)   [the thimble b matches the idempotent of b]", 2, "chi_b(gamma_c^-1)   [the thimble b matches the idempotent of the dual b*]", _, "NONE"]];
chk["O3 untwisted column: v_b(0) |G|/dim b = - (the twisted constant) for every b (the elementary factor 1/rho = -2/hbar of the untwisted column)",
  useConv > 0 && And @@ Table[near0[res[[b, 5]] + res[[b, 2 + useConv]]], {b, Length[cols]}]];
chk["O3 the twisted constants are the same for all thimbles b (one normalisation of the thimble basis)",
  useConv > 0 && constQ[res[[All, 2 + useConv]]]];
Print["  (the common constant, with the normalisation of the thimbles by positive tail coefficients: ", If[useConv > 0, fmt[res[[1, 2 + useConv]]], None], ")"];
leadRow[Pm_, b_] := Module[{mm, e},
   mm = Min[Table[If[Pm[[b, c]] === 0, Infinity, expRange[Pm[[b, c]], q][[1]]], {c, nc}]];
   N[Simplify[Table[If[Pm[[b, c]] === 0, 0, e = Together[Pm[[b, c]]]; If[expRange[e, q][[1]] == mm, lowCoef[e, q], 0]], {c, nc}]], 60]];
o3ok[Pm_, bs_] := And @@ Table[constQ[kapRow[leadRow[Pm, b], b, Max[useConv, 1]]], {b, bs}];
ctrl["two irreps of equal dimension swapped in the columns of R (the labelling of the thimbles): O3 fails",
  Module[{sw, Rs, Ps}, sw = First[Select[Subsets[Range[Length[cols]], {2}], dims[[bOf[[#[[1]]]]]] == dims[[bOf[[#[[2]]]]]] &]];
    Rs = R; Rs[[All, sw]] = R[[All, Reverse[sw]]]; Ps = Simplify[Inverse[Rs] . Dq . DiagonalMatrix[Dk] . Xi];
    Print["   (swapped thimbles ", cols[[sw]], ")"]; ! o3ok[Ps, sw]]];
If[grp === "e6",
  ctrl["e6: the labelling-A exchange of the rays 1<->5, 2<->4 in B (rmk:E6Ilabelling) breaks O3 for some thimble",
    Module[{Ps}, Ps = Simplify[Rinv . Dq . DiagonalMatrix[Dk] . Xi[[{1, 6, 5, 4, 3, 2, 7}]]]; ! o3ok[Ps, Range[Length[cols]]]]]];

(* ============================== O4 ============================== *)
If[grp === "e7",
  section["O4  the typed R(q) against the certified e7-R.m"];
  Module[{rRel = "e7-iritani/data/route2e7/rE7/data/e7-R.m", rd, Rf},
    rd = hgGet[rRel]; Print["  input ", rRel, "  sha256 ", hgSha[rRel]];
    Rf = ("R" /. Normal[rd]) /. qQ -> q;
    chk["e7: the typed R(q) of hg-R.m equals the R of e7-R.m (the certified decomposition matrix) entry by entry", Simplify[Rf - R] == ConstantArray[0, {8, 8}]]]];

finish["hg-op " <> grp];
