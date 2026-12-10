(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* e8lg-pinch.wls : the pinch expansion of the E8 curve at the 12 tacnodes, exactly, to weight 3.
   Family u = u(xi) + s LW.d (straight line in the characters), pinch variables mu = mu0 e^{eps V}, Lambda = Lambda0 + eps^2 LL,
   s = eps^2 (weights V ~ 1, eps ~ 1, so x ~ eps, L ~ s ~ eps^2).  Then eps^-4 P = F2 + eps F5 + eps^2 F3 + ..., F_w the part of
   weight w = a/2 + b + c of x^a L^b s^c.  Verified exactly, as polynomials in (V, LL) over Q(zeta_120), at a rational
   direction d (the census direction by default):
   (1) every term of weight below 2 vanishes;
   (2) F2 = R0 [(LL - a1 V^2)(LL - a2 V^2) - gamma LL - delta V^2 - gamma^2/4], the tacnode conic, with R0 = d_Lambda^2 P0/2,
       a_i = Lambda0 k_i^2/2, gamma = b1 + b2, delta = -(a2 b1 + a1 b2), b_i the sheet insertions along d (e8lg-ins.m);
   (3) the critical values of the conic are Lambda0/2 times w^(alpha).d for the two branches of e8lg-tac.m;
   (4) the first correction LL1 = -F5/d_LL F2 on the conic, in the uniformisation V = (2 sqrt(kappa)/(A - B)) sinh(theta),
       kappa = (a2 - a1)(b1 - b2)/2 ... [computed here from the conic], vanishes at both critical points, and whether it
       is proportional to LL0'(V) (a translation, as in lem:E7transl) is reported;
   (5) the second-order critical value LLcrit2 = LL2(Vc) - LL1'(Vc)^2/(2 LL0''(Vc)) at the saddle of the node contour, from
       LL2 = -(F3 + d_LL F5 LL1 + d_LL^2 F2 LL1^2/2)/d_LL F2, is compared with the second-order coefficient of the
       canonical coordinate u_alpha(t) of the census (e8lg-f2-100000000.m, t = 10^-8): (u - Lambda0 - t Lambda0/2 w.d)/t^2.
   Reads e8-group-data.m, curveE8-op.m, e8-prep.m, e8lg-ins.m, e8lg-tac.m, e8lg-f2-100000000.m.  Writes e8lg-pinch.m. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
spDir = pkgOut;
dataDir = pkgData <> "/e8"; outDir = pkgOut;
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
istr[e_] := ToString[e, InputForm];
args = Rest[$ScriptCommandLine];
dvec = If[Length[args] >= 1, ToExpression[args[[1]]], {1, 3, -2, 5, 2, -7, 4, 3}];
gd = Get[dataDir <> "/e8-group-data.m"]; cd0 = Get[dataDir <> "/curveE8-op.m"]; pr = Get[dataDir <> "/e8-prep.m"];
insd = Get[dataDir <> "/e8lg-ins.m"]; tacd = Get[dataDir <> "/e8lg-tac.m"]; cs = Get[dataDir <> "/e8lg-f2-100000000.m"];
{LW, wch, cyc, irrNames} = {"LW", "wch", "cyclotomic", "irrNames"} /. gd;
{Pe0, d} = {"Pe", "d"} /. cd0; {D1, H2, C3} = {"D1", "H2", "C3"} /. pr; insertions = "insertions" /. insd; tacnodes = "tacnodes" /. tacd;
uCensus = "u" /. cs; dCensus = "d" /. cs; tCensus = 1/("TINV" /. cs);
Print["direction d = ", dvec, If[dvec === dCensus, "  (the census direction: the second-order cross-check applies)", "  (not the census direction)"]];
redW[e_] := PolynomialRemainder[Expand[e], cyc, w];
atW[poly_, j_] := redW[Expand[poly /. mu -> w^j] /. w^m_ :> w^Mod[m, 120]];
wnum = N[Exp[2 Pi I/120], 50]; num[e_] := N[e /. w -> wnum, 40];
PLam0 = Sum[(-Lam)^e Pe0[[e + 1]], {e, 0, d}];
D1get[i_] := If[i == 3, -D[PLam0, Lam], Select[D1, #[[1]] == i &][[1, 2]]];
H2get[i_, j_] := Module[{s = Sort[{i, j}], n3, o}, n3 = Count[s, 3]; o = DeleteCases[s, 3];
   Which[n3 == 2, D[PLam0, {Lam, 2}], n3 == 1, -D[D1get[o[[1]]], Lam], True, Select[H2, #[[1]] == s[[1]] && #[[2]] == s[[2]] &][[1, 3]]]];
C3get[i_, j_, k_] := Module[{s = Sort[{i, j, k}], n3, o}, n3 = Count[s, 3]; o = DeleteCases[s, 3];
   Which[n3 == 3, -D[PLam0, {Lam, 3}], n3 == 2, D[D1get[o[[1]]], {Lam, 2}], n3 == 1, -D[H2get[o[[1]], o[[2]]], Lam], True, Select[C3, #[[1 ;; 3]] == s &][[1, 4]]]];
rv = LW . dvec;
P1 = Expand[Sum[rv[[i]] D1get[i], {i, 8}]];
P2 = Expand[(1/2) Sum[rv[[i]] rv[[j]] H2get[i, j], {i, 8}, {j, 8}]];
P3 = Expand[(1/6) Sum[rv[[i]] rv[[j]] rv[[k]] C3get[i, j, k], {i, 8}, {j, 8}, {k, 8}]];
Print["[", tm[], " s] Taylor coefficients P1, P2, P3 along d assembled"];
Th[poly_, a_] := Nest[Expand[mu D[#, mu]] &, poly, a];
(* the derivative polynomials Theta^a d_Lambda^b Q for Q = P0, P1, P2, P3, precomputed once; TAB[[c+1, b+1, a+1]] *)
TAB = Table[Module[{Qb = D[{PLam0, P1, P2, P3}[[c + 1]], {Lam, b}]}, NestList[Expand[mu D[#, mu]] &, Qb, 6]], {c, 0, 3}, {b, 0, 3}];
Print["[", tm[], " s] derivative tables precomputed"];
(* Taylor coefficient of x^a L^b of Q(mu0 e^x, Lambda0 + L) at the point *)
tc[c_, a_, b_, j_, L0_] := atW[TAB[[c + 1, b + 1, a + 1]] /. Lam -> L0, j]/(a! b!);      (* c = 0..3 selects P0, P1, P2, P3 *)
wrow[a_] := wch[[a, 2 ;; 9]]; idx[nm_] := Position[irrNames, nm][[1, 1]];
slope[nm_, L0_] := redW[(L0/2) wrow[idx[nm]] . dvec];
insAlong[nm_, j_] := Module[{sh = Select[insertions, #[[1]] === nm &][[1]], j2},          (* the sheet insertion along d at mu0 = w^j *)
   j2 = If[sh[[5]] == 2, j/2, j]; redW[Sum[dvec[[c]] atW[sh[[6, c]] /. sh[[3]] -> mu, j2], {c, 8}]]];
sheetName[k_, L0_, j_] := Which[k == 15/2, If[redW[atW[nu^15 + nu^-15 /. nu -> mu, j/2] - L0] === 0, "Q+", "Q-"], True, "C" <> ToString[k]];
out = {};
Do[Module[{j = t[[1]], L0 = t[[2]], k1 = t[[3, 1]], k2 = t[[3, 2]], bp = t[[4]], bm = t[[5]], F, Fw, R0, a1, a2, b1, b2, gam, del, kap, conic, ok0,
    A, B, ycrit, lp, lm, F2, F5, F3, dF2, LL0p, LL1, transl, Vc, L1c, LL2, L2crit, ucen, mnum, sheetnames},
   Print["== tacnode j=", j, " L0=", istr[L0], " k=", istr[{k1, k2}], "  branches ", bp, " (sum), ", bm, " (difference) ==   [", tm[], " s]"];
   (* the pinch expansion: weights 0..3 *)
   F = Sum[Sum[eps^(a + 2 b + 2 c - 4) V^a LL^b tc[c, a, b, j, L0], {a, 0, 6 - 2 b - 2 c}], {c, 0, 3}, {b, 0, 3 - c}];
   F = Collect[Expand[F], {eps, V, LL}, redW];
   Fw[m_] := Coefficient[F, eps, m];                                         (* weight 2 + m/2 *)
   ok0 = And @@ Table[Fw[m] === 0, {m, -4, -1}];
   check["j=" <> ToString[j] <> ": every term of weight below 2 vanishes (weights 0, 1/2, 1, 3/2)", ok0];
   F2 = Fw[0]; F5 = Fw[1]; F3 = Fw[2];
   R0 = tc[0, 0, 2, j, L0]; a1 = L0 k1^2/2; a2 = L0 k2^2/2;
   sheetnames = {sheetName[k1, L0, j], sheetName[k2, L0, j]};
   b1 = insAlong[sheetnames[[1]], j]; b2 = insAlong[sheetnames[[2]], j];
   gam = redW[b1 + b2]; del = redW[-(a2 b1 + a1 b2)];
   (* with M = LL - gamma/2 the conic (M - a1 V^2)(M - a2 V^2) = kappa V^2 reads (LL - a1 V^2)(LL - a2 V^2) - gamma LL - delta V^2 + gamma^2/4 = 0,
      delta = kappa - gamma (a1 + a2)/2; the constant +gamma^2/4 is the node identity (a double root over V = 0) *)
   conic = Collect[Expand[R0 ((LL - a1 V^2) (LL - a2 V^2) - gam LL - del V^2 + gam^2/4)], {V, LL}, redW];
   check["j=" <> ToString[j] <> ": F2 = R0 [(LL - a1 V^2)(LL - a2 V^2) - gamma LL - delta V^2 + gamma^2/4] exactly, the tacnode conic with the sheet data of e8lg-ins.m",
     Collect[Expand[F2 - conic], {V, LL}, redW] === 0];
   (* critical values of the conic: with M = LL - gamma/2, (M - a1 V^2)(M - a2 V^2) = kappa V^2, kappa = gamma (a1 + a2)/2 + delta *)
   kap = redW[gam (a1 + a2)/2 + del];
   lp = redW[gam/2 + kap/(k1 + k2)^2 (L0/2)^(-1) (L0/2)];                          (* = gamma/2 + kappa/(k1+k2)^2 up to the sign convention below *)
   (* the critical values: M = -kappa/(k1 -+ k2)^2 * sign: for a_i = Lambda0 k_i^2/2 the two values are gamma/2 + kappa/((L0/2)(k1 +- k2)^2)... recompute directly *)
   Module[{tt, Mt, Vt2, crit},
    (* rational parametrisation by the slope tt = M/V^2: V^2 = kappa/((tt - a1)(tt - a2)), M = tt V^2; dM/dtt = 0 <=> tt^2 = a1 a2 *)
    crit = Table[redW[gam/2 + kap tt/((tt - a1) (tt - a2))], {tt, {k1 k2 L0/2, -k1 k2 L0/2}}];   (* tt = +- sqrt(a1 a2) = +- L0 k1 k2/2 *)
    lp = crit[[1]]; lm = crit[[2]]];
   check["j=" <> ToString[j] <> ": the two critical values of the conic are (Lambda0/2) w^(alpha).d for the branches " <> bp <> " and " <> bm <> " of e8lg-tac.m",
     Sort[{redW[lp - slope[bp, L0]], redW[lm - slope[bm, L0]]}] === {0, 0} || Sort[{redW[lp - slope[bm, L0]], redW[lm - slope[bp, L0]]}] === {0, 0}];
   Print["    R0 = ", num[R0], ";  gamma = ", num[gam], ";  delta = ", num[del], ";  kappa = ", num[kap], ";  critical values ", num[{lp, lm}], " vs slopes ", num[{slope[bp, L0], slope[bm, L0]}]];
   (* the sheet LL0(V) of the conic through the real saddle, numerically at 40 digits, and the first correction *)
   dF2 = D[F2, LL];
   Module[{F2n = num[F2], F5n = num[F5], F3n = num[F3], sols, LL0, LL1f, Vs, ratios, cvals, secs},
    (* the two sheets of the conic over V: LL0(V) roots of F2n; pick the one carrying the sum branch: at large V it is
       ~ the a_i V^2 with ... we simply examine both critical points: dLL/dV = 0 on the conic <=> d_V F2 = 0 *)
    sols = {V, LL} /. NSolve[{F2n == 0, D[F2n, V] == 0}, {V, LL}, WorkingPrecision -> 40];
    sols = Select[sols, Abs[#[[1]]] > 10^-20 &];
    Print["    critical points (V, LL) of the conic: ", N[sols, 8]];
    (* first correction at each critical point: LL1(Vc) = -F5/d_LL F2 there *)
    L1c = Table[-(F5n /. {V -> s[[1]], LL -> s[[2]]})/(D[F2n, LL] /. {V -> s[[1]], LL -> s[[2]]}), {s, sols}];
    check["j=" <> ToString[j] <> ": the first (odd) correction LL1 = -F5/d_LL F2 vanishes at every critical point of the conic (no eps^1 term in the critical values)", Max[Abs[L1c]] < 10^-25];
    (* translation test: LL1/LL0' constant along the conic? sample the sheet through each critical point *)
    ratios = Table[Module[{Vc = s[[1]], Lc = s[[2]], pts, vals},
       pts = Table[Vc (1 + 3/10 q), {q, {-2, -1, 1, 2, 3}}];                    (* off the saddle itself, where LL1/LL0' is 0/0 *)
       vals = Table[Module[{Lv, l1, l0p},
          Lv = LL /. First[SortBy[NSolve[(F2n /. V -> Vp) == 0, LL, WorkingPrecision -> 40], Abs[(LL /. #) - Lc] &]];
          l1 = -(F5n /. {V -> Vp, LL -> Lv})/(D[F2n, LL] /. {V -> Vp, LL -> Lv});
          l0p = -(D[F2n, V] /. {V -> Vp, LL -> Lv})/(D[F2n, LL] /. {V -> Vp, LL -> Lv});
          l1/l0p], {Vp, pts}];
       {N[vals, 10], Max[Abs[vals - Mean[vals]]] < 10^-20}], {s, sols}];
    Print["    LL1/LL0' sampled along the sheet through each critical point (a translation iff constant): ", ratios[[All, 1]]];
    Print["    translation: ", ratios[[All, 2]]];
    (* second-order critical value at each critical point *)
    secs = Table[Module[{Vc = s[[1]], Lc = s[[2]], dLL, LL1v, LL1p, LL0pp, LL2v, h = 10^-8},
       dLL = D[F2n, LL] /. {V -> Vc, LL -> Lc};
       LL1v[Vp_] := Module[{Lv = LL /. First[SortBy[NSolve[(F2n /. V -> Vp) == 0, LL, WorkingPrecision -> 40], Abs[(LL /. #) - Lc] &]]},
         -(F5n /. {V -> Vp, LL -> Lv})/(D[F2n, LL] /. {V -> Vp, LL -> Lv})];
       LL1p = (LL1v[Vc + h] - LL1v[Vc - h])/(2 h);                             (* LL1'(Vc), finite difference at 40 digits *)
       LL0pp = Module[{Fv = D[F2n, V], Fvv = D[F2n, {V, 2}], Fl = D[F2n, LL]}, -(Fvv/Fl) /. {V -> Vc, LL -> Lc}];   (* LL0''(Vc) since LL0'(Vc) = 0 *)
       LL2v = -((F3n /. {V -> Vc, LL -> Lc}) + (D[F5n, LL] /. {V -> Vc, LL -> Lc}) 0 + 0)/dLL;   (* LL1(Vc) = 0 kills the mixed terms *)
       {Lc, LL2v - LL1p^2/(2 LL0pp)}], {s, sols}];
    Print["    second-order critical values (LL0(Vc), LLcrit2): ", N[secs, 12]];
    (* cross-check against the census canonical coordinates, if d is the census direction *)
    If[dvec === dCensus,
     Module[{alph, ucv, mc, ok = True, rep = {}},
      Do[alph = If[Abs[sec[[1]] - num[slope[bp, L0]]] < 10^-20, bp, bm];
         ucv = Select[uCensus, #[[1]] === alph &][[1, 3]];
         mc = (ucv - L0 - tCensus num[slope[alph, L0]])/tCensus^2;
         AppendTo[rep, {alph, N[sec[[2]], 10], N[mc, 10], N[Abs[sec[[2]] - mc]/Max[1, Abs[mc]], 3]}];
         ok = ok && Abs[sec[[2]] - mc] < 10^-5 Max[1, Abs[mc]], {sec, secs}];
      Print["    second order: {branch, LLcrit2 exact from the pinch expansion, (u_alpha - Lambda0 - t Lambda0/2 w.d)/t^2 from the census, relative difference}: ", rep];
      check["j=" <> ToString[j] <> ": the second-order critical values of the tacnode saddles equal the second-order coefficients of the canonical coordinates u_alpha(t) of the census (relative error below 10^-5, t = 10^-8)", ok]]];
    AppendTo[out, {j, L0, {k1, k2}, R0, gam, del, kap, lp, lm, sols, L1c, secs}]]],
  {t, tacnodes}];
Put[{"d" -> dvec, "pinch" -> out, "note" -> "per tacnode {j, L0, {k1,k2}, R0, gamma, delta, kappa, ell_+, ell_-, critical points (V, LL) numeric, LL1 at them, {LL0(Vc), LLcrit2}}"}, outDir <> "/e8lg-pinch.m"];
Print["done in ", tm[], " s"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
