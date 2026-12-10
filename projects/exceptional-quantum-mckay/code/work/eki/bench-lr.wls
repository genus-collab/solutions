(* [work] location block inserted by the archive builder (4 Oct 2026; see work/README.md): Global`TCWork = the nearest folder above this file that holds TCWORK-ROOT.txt (the work/ folder), Global`TCProj = its parent (the project folder), found from $InputFileName (file read by Get) or else from the first element of $ScriptCommandLine (wolframscript -file, tc-launch.wls); the laptop paths of the original are written as Global`TCWork <> "..." and Global`TCProj <> "..." (work/REWRITES.tsv).  NON-FATAL variant (fix pass, 4 Oct 2026), used because this file locates its own folder: outside a work/ tree both are set to the non-existent folder /TCWORK-ROOT-NOT-FOUND (a NOTE goes to stderr) and the file continues, as the original did on a machine without the laptop paths. *)
Module[{tcC, tcF, tcR = "", tcD, tcP, tcN}, tcC = Select[{If[StringQ[$InputFileName], $InputFileName, ""], If[ListQ[$ScriptCommandLine] && Length[$ScriptCommandLine] > 0 && StringQ[First[$ScriptCommandLine]], First[$ScriptCommandLine], ""]}, # =!= "" &]; Do[tcD = DirectoryName[ExpandFileName[tcF]]; tcN = 0; While[tcR === "" && StringQ[tcD] && tcD =!= "" && tcN++ < 200, If[FileExistsQ[FileNameJoin[{tcD, "TCWORK-ROOT.txt"}]], tcR = tcD, tcP = ParentDirectory[tcD]; tcD = If[tcP === tcD, "", tcP]]]; If[tcR =!= "", Break[]], {tcF, tcC}]; Which[tcR =!= "", Global`TCWork = StringReplace[StringReplace[tcR, "\\" -> "/"], RegularExpression["/+$"] -> ""]; Global`TCProj = StringReplace[ParentDirectory[Global`TCWork], "\\" -> "/"], StringQ[Global`TCWork] && FileExistsQ[FileNameJoin[{Global`TCWork, "TCWORK-ROOT.txt"}]], Null, True, Global`TCWork = "/TCWORK-ROOT-NOT-FOUND/work"; Global`TCProj = "/TCWORK-ROOT-NOT-FOUND"; WriteString["stderr", "NOTE  [work] no TCWORK-ROOT.txt in any folder above " <> ToString[tcC] <> ": this file locates its own folder and runs outside the archived work/ tree; its former laptop paths (Global`TCWork, Global`TCProj) point to the non-existent folder /TCWORK-ROOT-NOT-FOUND\n"]]];
(* eklg-lr.wls : Part A, step A3 for E6 and E7 -- the continuation of ONE ray period from the orbifold point to large radius, by contour deformation.
   This is e6lg-lr.wls (validated 2026-09-23 on the E6 rays 0, 2, 3 to t = 3/2; cluster bundle e6i-sweep) generalised to a curve with n sheets:
   E6 (n = 2, the quadratic formula, as before) and E7 (n = 3).  Every step that chose between "the root" and "the other root" now chooses among
   all the roots at the point (the other root = the nearest other root), and the node rule uses w = (L - L')/(u - u_n), L' the partner root
   (for n = 2 this is the former (2 p_a L + p_b)/(u - u_n) divided by the analytic nonvanishing p_a).  The geometry (polygon deformation, pushes,
   crossing and parity guards, transparent zeros, dense tracking, adaptive quadrature, the independent sheet assignment) is unchanged.
   Arguments: T ray [dd] [Tmax] [h] [dtSample] [delta] [tag] [detourSide] [hp]
     T          6 or 7
     ray        E6: k in 0..11 (mu = e^{i pi k/6} e^u on the sheet Lambda_B = mu^6 + mu^-6 at the orbifold point)
                E7: i in 1..8, the i-th chosen ray {k, m} of Part B (data/e7lg-rays.m): mu = e^{i pi m/k} e^u on the component C_k: Lambda = mu^k + mu^-k
     dd         the Dynkin labels of the direction d (defaults E6 {1,1,1,2,3,4}, E7 {1,1,1,2,3,4,5}: the large-radius exponents <lambda_p, d> distinct)
     Tmax       the end of the path X = xi + t d (default 3);  h = 2 nu/z (default -1/50 - I);  dtSample the sample spacing (default 1/2)
     delta      the clearance of the contour from the singular points (default 1/20);  tag the output label (must not start with "-")
     detourSide the side of the initial semicircle of a special ray (+1 above, -1 below; default E6 as in e6lg-lr.wls, E7 +1 as in Part B)
     hp         the working precision of the curve data (default E6 80, E7 100)
   E7 CURVE (the notation of e7lg-rays.wls): P(mu, Lambda; u) = sum_j A_j(mu; u) Lambda^j from data/e7lg/curveE7-raw.m (lambda = -Lambda), the seven
   fundamental characters u(X) from the power sums over the 56 weights, the 126 roots and the 576 orbit (the recipe of e7lg-model2.wls), checked
   at xi (u = (-2, 3, -3, 0, 1, 0, 0)); A_0 = prod over the 56 weights (mu - e^{<omega,X>}) (checked), so the zeros of Lambda are explicit;
   A_3 = -mu^22 (mu-1)^2 (mu+1)^2 (mu^2+1)^4 is independent of u: the poles of Lambda sit at mu^4 = 1 for all t; the extreme coefficients of every
   A_j are u-independent, so on C_k the root is ~ mu^-k at the left end and ~ mu^k at the right end with constant 1, for all t (checked).  The three
   roots at a point come from the Aberth-Ehrlich iteration started on the circles of the Newton polygon of the coefficient moduli (the roots at
   the ends differ by factors e^{2U} and more); the discriminant of the cubic in Lambda and its mu-derivatives from the values of A_j and their
   derivatives.  At t = 1e-3 the discriminant (degree 168 after mu^28) has only simple roots (branch points) and double roots (nodes: 66 + 36 along
   d = (1,1,1,2,3,4,5), 60 + 48 along (1,...,1)); the nodes persist along the path.
   Output: data/e6lg-lr-k<k><tag>.m (E6, as before) or data/e7lg-lr-r<i><tag>.m (E7), read by the fit script. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sf[x_] := ToString[N[x, 5], InputForm];
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
dataDir = spDir <> "/data";
pkgD = (Global`TCProj <> "/scripts/data");
spRoot = (Global`TCWork);
findData[name_, alts_List] := Module[{c = Select[Prepend[(# <> "/" <> name) & /@ alts, dataDir <> "/" <> name], FileExistsQ]},
   If[c === {}, Print["FAIL  data file not found: ", name]; Exit[2], First[c]]];
args = Rest[$ScriptCommandLine];
argOr[i_, def_] := If[Length[args] >= i && StringTrim[args[[i]]] =!= "", ToExpression[args[[i]]], def];
TT = argOr[1, 7]; rayArg = argOr[2, 1];
If[! MemberQ[{6, 7}, TT], Print["FAIL  T must be 6 or 7"]; Exit[2]];
dd = argOr[3, If[TT == 6, {1, 1, 1, 2, 3, 4}, {1, 1, 1, 2, 3, 4, 5}]]; Tmax = argOr[4, 3]; hV = argOr[5, -1/50 - I]; dtSample = argOr[6, 1/2]; delta = argOr[7, 1/20];
tag = If[Length[args] >= 8, StringTrim[args[[8]]], ""];
hp = argOr[10, If[TT == 6, 80, 100]]; hpN = If[TT == 6, 40, 50];
If[Re[hV] >= 0, Print["FAIL  Re h must be negative"]; Exit[1]];
Print["  script directory ", spDir, ";  data from ", dataDir, " (or the package / scratchpad folders)"];
(* ---------- the group data, the ray, the weights of the curve ---------- *)
If[TT == 6,
  data = Get[findData["e6-group-data.m", {pkgD <> "/e6"}]]; op = Get[findData["e6lg-op.m", {spRoot <> "/e6i/data"}]];
  {Cart, marks, M} = {"Cart", "marks", "Mmat"} /. data; {iotaRay, q1c} = {"iotaB", "q1c"} /. op;
  rk = 6; nSh = 2; Nw = 24; cN = 3; kS = 6; mRay = rayArg; special = EvenQ[mRay]; r0 = 1/5;
  detourSide = argOr[9, If[Mod[mRay, 4] == 2, -1, 1]];
  Module[{refl, orbit, fw0 = Inverse[Cart]},
   refl[i_][v_] := v - (Cart . v)[[i]] UnitVector[6, i];
   orbit[v0_] := FixedPoint[Union[#, Flatten[Table[refl[i] /@ #, {i, 6}], 1]] &, {v0}];
   orbs6 = orbit /@ fw0]; Wts = orbs6[[1]],
  data = Get[findData["e7-group-data.m", {pkgD <> "/e7"}]]; {Cart, marks, M} = {"Cart", "marks", "Mmat"} /. data;
  orbF = Get[findData["e7-orbits.m", {pkgD <> "/e7"}]]; orbs7 = "orbits" /. orbF; roots7 = "roots" /. orbF;
  raysD = Get[findData["e7lg-rays.m", {spRoot <> "/eki/data"}]];
  {kS, mRay} = ("chosen" /. raysD)[[rayArg]];
  special = Association["census" /. raysD][kS][[mRay + 1, 2]];
  iotaRay = Association["iotaB" /. raysD][kS];
  rk = 7; nSh = 3; Nw = 48; cN = 3; r0 = 6/(5 kS);
  detourSide = argOr[9, 1];
  Wts = orbs7[[6]]];
Print["eklg-lr.wls   ", DateString[], "   type E", TT, ", ray ", rayArg, ": mu = e^{i pi ", mRay, "/", kS, "} e^u on the sheet ~ mu^-+", kS, If[special, ", special: detoured " <> If[detourSide == 1, "above", "below"] <> " along |u| = " <> ToString[r0, InputForm], ", clean"],
  ";  d = ", dd, " (Dynkin labels), T = ", Tmax, ", h = ", N[hV, 6], ", sample spacing ", N[dtSample], ", clearance delta = ", N[delta], ", hp = ", hp];
wN = Exp[2 Pi I/Nw]; toC[e_] := Expand[e /. w -> wN];
fw = Inverse[Cart]; dRoot = fw . dd;
nWt = Length[Wts];
valW = (# . dd) & /@ Wts;                                            (* <omega, d> *)
phW = wN^(-(# . marks)) & /@ Wts;                                    (* e^{<omega, xi>} *)
vMax = Max[Abs[valW]] + Max[marks . dd, 1];
vC = fw[[cN]] . dd;                                                  (* <omega_c, d>: lambda_C = 2 omega_c *)
Print["  ", nWt, " weights, valuations <omega, d> in [", Min[valW], ", ", Max[valW], "];  <omega_c, d> = ", vC, ";  speed bound ", vMax];
MN = N[toC[M], hp];
vals[t_] := N[phW Exp[SetPrecision[t, hp] valW], hp];
horner[cl_, m_] := Fold[#1 m + #2 &, 0, Reverse[cl]];
hornerD[cl_, m_] := Fold[#1 m + #2 &, 0, Reverse[Table[(j - 1) cl[[j]], {j, 2, Length[cl]}]]];
hornerD2[cl_, m_] := Fold[#1 m + #2 &, 0, Reverse[Table[(j - 1) (j - 2) cl[[j]], {j, 3, Length[cl]}]]];
pcList[cv_, ms_List] := Module[{a = cv["a"]}, Times @@ Table[a[[j]] - ms, {j, nWt}]];
muOf[us_] := Exp[SetPrecision[us, hp] + I Pi mRay/kS];
muOfN[us_] := Exp[SetPrecision[us, hpN] + I Pi mRay/kS];
logDist[r_, ref_] := Abs[Log[r/ref]];
(* ---------- the curve at t: the roots at a list of mu's, the discriminant, the end asymptotics ---------- *)
If[TT == 6,
  orbGrp = Table[Module[{vs = (# . dd) & /@ orbs6[[i]], ph = wN^(-(# . marks)) & /@ orbs6[[i]], distinct},
     distinct = Union[vs]; {distinct, Table[N[Total[Pick[ph, Thread[vs == v]]], hp], {v, distinct}]}], {i, 6}];
  Ys = {Y1, Y2, Y3, Y4, Y5, Y6};
  Yof[t_] := Table[orbGrp[[i, 2]] . Exp[SetPrecision[t, hp] orbGrp[[i, 1]]], {i, 6}];
  pbList[t_] := PadRight[Join[{0, 0, 0}, N[q1c /. Thread[Ys -> Yof[t]], hp]], 28];
  curveAt[t_] := Module[{pb = pbList[t]}, <|"t" -> t, "a" -> vals[t], "pb" -> pb, "cL" -> pb[[4]], "cR" -> -pb[[25]]|>];
  paOf[m_] := m^9 (m^3 - 1)^3;  paD[m_] := 9 m^8 (m^3 - 1)^3 + 9 m^11 (m^3 - 1)^2;  paD2[m_] := 72 m^7 (m^3 - 1)^3 + 180 m^10 (m^3 - 1)^2 + 54 m^13 (m^3 - 1);
  discAll[cv_, ms_List] := Module[{a = cv["a"], pb, pbd, pbd2, pa, pad, pad2, pc, pcd, pcd2, s1, s2},
     pb = horner[cv["pb"], ms]; pbd = hornerD[cv["pb"], ms]; pbd2 = hornerD2[cv["pb"], ms]; pa = paOf[ms]; pad = paD[ms]; pad2 = paD2[ms];
     pc = pcList[cv, ms]; s1 = Total[Table[1/(a[[j]] - ms), {j, 27}]]; s2 = Total[Table[1/(a[[j]] - ms)^2, {j, 27}]]; pcd = -pc s1; pcd2 = pc (s1^2 - s2);
     {pb^2 - 4 pa pc, 2 pb pbd - 4 (pad pc + pa pcd), 2 pbd^2 + 2 pb pbd2 - 4 (pad2 pc + 2 pad pcd + pa pcd2), Abs[pb]^2 + 4 Abs[pa pc]}];
  rootsList[cv_, ms_List] := Module[{A = paOf[ms], B = horner[cv["pb"], ms], C0 = pcList[cv, ms], sq, q, s},
     sq = Sqrt[B^2 - 4 A C0]; s = MapThread[If[Abs[#1 + #2] >= Abs[#1 - #2], 1, -1] &, {B, sq}]; q = -(B + s sq)/2;
     {q/A, C0/q}];
  (* the nonzero root at a zero of Lambda *)
  otherAtZero[cv_, m_] := Abs[-horner[cv["pb"], m]/paOf[m]];
  discCoefInit[cv_] := Module[{pb = cv["pb"], pc, pal},
     pc = PadRight[CoefficientList[Expand[Times @@ (cv["a"] - mu)], mu], 28]; pal = PadRight[CoefficientList[mu^9 (mu^3 - 1)^3, mu], 28];
     Drop[ListConvolve[pb, pb, {1, -1}, 0] - 4 ListConvolve[pal, pc, {1, -1}, 0], 6]];
  poleArgs = Table[2 Pi j/3, {j, 0, 2}]; expectNodes = 15; expectBP = 12,
  (* ---- E7 ---- *)
  raw = Get[findData["curveE7-raw.m", {pkgD <> "/e7lg"}]];
  PL = Expand[(raw /. u[0] -> 1) /. \[Lambda] -> -Lam /. \[Mu] -> mu]; uS = Table[u[i], {i, 7}];
  cfPol = Table[CoefficientList[Coefficient[PL, Lam, j], mu], {j, 0, 3}];
  A3list = cfPol[[4]];
  grp7 = Table[{N[wN^(-(# . marks)) & /@ ws, hp], (# . dd) & /@ ws}, {ws, {Wts, roots7, orbs7[[7]]}}];
  uOf7[t_] := Module[{ex, p, P133, y576, e1, e2, e3, e4, E2},
     ex[g_, k_] := Total[grp7[[g, 1]]^k Exp[k SetPrecision[t, hp] grp7[[g, 2]]]];
     p = Table[ex[1, k], {k, 4}]; P133 = {ex[2, 1] + 7, ex[2, 2] + 7}; y576 = ex[3, 1];
     e1 = p[[1]]; e2 = (p[[1]]^2 - p[[2]])/2; e3 = (p[[1]]^3 - 3 p[[1]] p[[2]] + 2 p[[3]])/6;
     e4 = (p[[1]]^4 - 6 p[[1]]^2 p[[2]] + 3 p[[2]]^2 + 8 p[[1]] p[[3]] - 6 p[[4]])/24; E2 = (P133[[1]]^2 - P133[[2]])/2;
     {P133[[1]], E2 - P133[[1]], e4 - e2, e3 - e1, e2 - 1, e1, y576 + 6 e1}];
  curveAt[t_] := Module[{uv = uOf7[t]}, <|"t" -> t, "a" -> vals[t], "A1" -> N[cfPol[[2]] /. Thread[uS -> uv], hp], "A2" -> N[cfPol[[3]] /. Thread[uS -> uv], hp], "cL" -> 1, "cR" -> 1|>];
  (* the discriminant of the cubic a L^3 + b L^2 + c L + d and its first and second derivatives along mu, from the values and derivatives of the
     coefficients (A_3 = a, A_2 = b, A_1 = c, A_0 = d); the scale is the sum of the moduli of the five terms *)
  Module[{sa, sb, sc, sd, vv, ds},
   vv = {sa, sb, sc, sd}; ds = 18 sa sb sc sd - 4 sb^3 sd + sb^2 sc^2 - 4 sa sc^3 - 27 sa^2 sd^2;
   discF = Function @@ {vv, ds}; discG = Function @@ {vv, D[ds, {vv}]}; discH = Function @@ {vv, D[ds, {vv, 2}]}];
  discAll[cv_, ms_List] := Module[{a0 = cv["a"], x, x1, x2, pc, s1, s2, g, hs, D0, D1, D2},
     pc = pcList[cv, ms]; s1 = Total[Table[1/(a0[[j]] - ms), {j, nWt}]]; s2 = Total[Table[1/(a0[[j]] - ms)^2, {j, nWt}]];
     x = {horner[A3list, ms], horner[cv["A2"], ms], horner[cv["A1"], ms], pc};
     x1 = {hornerD[A3list, ms], hornerD[cv["A2"], ms], hornerD[cv["A1"], ms], -pc s1};
     x2 = {hornerD2[A3list, ms], hornerD2[cv["A2"], ms], hornerD2[cv["A1"], ms], pc (s1^2 - s2)};
     D0 = discF @@ x; g = discG @@ x; hs = discH @@ x;
     D1 = Sum[g[[i]] x1[[i]], {i, 4}]; D2 = Sum[hs[[i, j]] x1[[i]] x1[[j]], {i, 4}, {j, 4}] + Sum[g[[i]] x2[[i]], {i, 4}];
     {D0, D1, D2, 18 Abs[x[[1]] x[[2]] x[[3]] x[[4]]] + 4 Abs[x[[2]]^3 x[[4]]] + Abs[x[[2]]^2 x[[3]]^2] + 4 Abs[x[[1]] x[[3]]^3] + 27 Abs[x[[1]]^2 x[[4]]^2]}];
  (* the three roots: the Newton polygon of the monic cubic (upper hull of the points (j, log|c_j|)) separates them by size, and each hull edge's
     roots start from the edge's own sub-polynomial -- an isolated root from -c_i/c_{i+1}, a pair from the stable quadratic formula on
     (c_i, c_{i+1}, c_{i+2}), three comparable roots from Cardano -- so that the Aberth-Ehrlich iteration only corrects for the neglected terms.
     The iteration runs at pA = 50 digits: the curve coefficients are evaluated at hp (where the cancellations happen), 50 digits suffice for
     the roots (the checks are at 1e-20 .. 1e-30).  An exactly vanishing coefficient (A_0 at a zero of Lambda) gives the exact start 0. *)
  pA = 50;
  lgA[x_] := If[x == 0, -1.*^5, N[Log[Abs[x]]]];
  hullEdges[l_List] := Module[{i = 0, out = {}, j, sl},
     While[i < 3, sl = Table[(l[[jj + 1]] - l[[i + 1]])/(jj - i), {jj, i + 1, 3}]; j = i + Last[Flatten[Position[sl, Max[sl]]]]; AppendTo[out, {i, j}]; i = j]; out];
  quad2[c0_, c1_, c2_] := Module[{sq = Sqrt[c1^2 - 4 c2 c0], q}, q = -(c1 + If[Abs[c1 + sq] >= Abs[c1 - sq], sq, -sq])/2;
     If[q == 0, {0 c0, 0 c0}, {q/c2, c0/q}]];
  cardano[c0_, c1_, c2_] := Module[{p, q, sq, s, a, b, om = Exp[2 Pi I/3]},
     p = c1 - c2^2/3; q = 2 c2^3/27 - c2 c1/3 + c0; sq = Sqrt[(q/2)^2 + (p/3)^3];
     s = If[Abs[-q/2 + sq] >= Abs[-q/2 - sq], -q/2 + sq, -q/2 - sq];
     If[s == 0, ConstantArray[-c2/3, 3], a = s^(1/3); b = -p/(3 a); Table[om^k a + om^-k b - c2/3, {k, 0, 2}]]];
  startsOf[cs_List] := Join @@ Table[Switch[ed[[2]] - ed[[1]],
       1, {-cs[[ed[[1]] + 1]]/cs[[ed[[2]] + 1]]},
       2, quad2[cs[[ed[[1]] + 1]], cs[[ed[[1]] + 2]], cs[[ed[[1]] + 3]]],
       3, cardano[cs[[1]], cs[[2]], cs[[3]]]], {ed, hullEdges[lgA /@ cs]}];
  aberthIt = 0; aberthBad = 0;
  cubicRoots[a3_, a2_, a1_, a0_] := Module[{c2, c1, c0, zs, it = 0, corr = Infinity, pz, dz, A, n = Length[a3], scl, pert = {1 + 10^-12, 1 + I 10^-12, 1 - 10^-12}},
     c2 = SetPrecision[a2/a3, pA]; c1 = SetPrecision[a1/a3, pA]; c0 = SetPrecision[a0/a3, pA];
     zs = SetPrecision[Transpose[Table[startsOf[{c0[[i]], c1[[i]], c2[[i]], 1}], {i, n}]] pert, pA];    (* tiny distinct offsets: no two starts coincide *)
     act = Range[n];                                                (* only the points not yet converged are iterated *)
     While[it < 60 && act =!= {},
       it++;
       Module[{z = zs[[All, act]], k2 = c2[[act]], k1 = c1[[act]], k0 = c0[[act]], pzz, dzz, AA, sc, cr},
        pzz = Table[((z[[s]] + k2) z[[s]] + k1) z[[s]] + k0, {s, 3}]; dzz = Table[(3 z[[s]] + 2 k2) z[[s]] + k1, {s, 3}];
        AA = Table[Module[{nw = pzz[[s]]/dzz[[s]], oth = Total[Table[1/(z[[s]] - z[[t]]), {t, DeleteCases[{1, 2, 3}, s]}]]}, nw/(1 - nw oth)], {s, 3}];
        z = SetPrecision[z - AA, pA]; zs[[All, act]] = z;
        sc = Max /@ Transpose[Abs[z]]; cr = Max /@ Transpose[Abs[AA]/(Abs[z] + 10^-(pA - 5) ConstantArray[sc, 3])];   (* relative, and absolute on the scale of the largest root: an exact zero root converges *)
        act = Pick[act, Thread[cr > 10^-(pA - 8)]]]];
     aberthIt = Max[aberthIt, it]; If[act =!= {}, aberthBad += Length[act]];
     zs];
  (* A_3 in its product form; A_0 as the product over the weights (no cancellation: pA + 10 digits suffice); A_1, A_2 by Horner at hp *)
  a3Prod[m_] := -m^22 (m - 1)^2 (m + 1)^2 (m^2 + 1)^4;
  rootsList[cv_, ms_List] := Module[{m2 = SetPrecision[ms, pA + 10]}, cubicRoots[a3Prod[m2], horner[cv["A2"], ms], horner[cv["A1"], ms], Module[{a = SetPrecision[cv["a"], pA + 10]}, Times @@ Table[a[[j]] - m2, {j, nWt}]]]];
  (* the smaller modulus of the two nonzero roots at a zero of Lambda (the roots of A_3 L^2 + A_2 L + A_1 there) *)
  otherAtZero[cv_, m_] := Module[{a = horner[A3list, m], b = horner[cv["A2"], m], c = horner[cv["A1"], m], sq, q},
     sq = Sqrt[b^2 - 4 a c]; q = -(b + If[Abs[b + sq] >= Abs[b - sq], sq, -sq])/2; Min[Abs[q/a], Abs[c/q]]];
  discCoefInit[cv_] := Module[{cfs, cvv, a, b, c, d, dl},
     cvv[x_, y_] := PadRight[ListConvolve[x, y, {1, -1}, 0], 200];
     a = N[A3list, hp]; b = cv["A2"]; c = cv["A1"]; d = CoefficientList[Expand[Times @@ (mu - cv["a"])], mu];
     dl = 18 cvv[cvv[a, b], cvv[c, d]] - 4 cvv[cvv[b, b], cvv[b, d]] + cvv[cvv[b, b], cvv[c, c]] - 4 cvv[cvv[a, c], cvv[c, c]] - 27 cvv[cvv[a, a], cvv[d, d]];
     dl = Drop[dl, 28]; While[Abs[Last[dl]] == 0, dl = Most[dl]]; dl];
  poleArgs = Table[2 Pi j/4, {j, 0, 3}]; expectNodes = 60; expectBP = 48];
(* the root nearest to a prediction: linear or logarithmic distance; the nearest OTHER root of a candidate list *)
selLin[c_, pred_] := c[[First[Ordering[Abs[c - pred], 1]]]];
selLog[c_, pred_] := c[[First[Ordering[Abs[Log[c/pred]], 1]]]];
otherLin[c_, L_] := c[[Ordering[Abs[c - L], 2][[2]]]];
otherLog[c_, L_] := c[[Ordering[Abs[Log[c/L]], 2][[2]]]];
leftRoot[cv_, u_] := Module[{m = muOf[{u}], c}, c = rootsList[cv, m][[All, 1]]; selLog[c, cv["cL"] m[[1]]^-kS]];
rightRoot[cv_, u_] := Module[{m = muOf[{u}], c}, c = rootsList[cv, m][[All, 1]]; selLog[c, cv["cR"] m[[1]]^kS]];
Print["BENCH"];
cv = curveAt[1/2];
us = Table[-20 + 40 i/2000 + I 0.1 Sin[i], {i, 2000}]; ms = muOf[us];
{tR, R} = AbsoluteTiming[rootsList[cv, ms]]; Print["rootsList on 2000 points: ", tR, " s, max Aberth iterations ", aberthIt, ", unconverged ", aberthBad];
res = Max[Table[Abs[horner[A3list, ms[[i]]] R[[s, i]]^3 + horner[cv["A2"], ms[[i]]] R[[s, i]]^2 + horner[cv["A1"], ms[[i]]] R[[s, i]] + pcList[cv, {ms[[i]]}][[1]]]/(Abs[horner[A3list, ms[[i]]] R[[s, i]]^3] + Abs[pcList[cv, {ms[[i]]}][[1]]] + Abs[horner[cv["A1"], ms[[i]]] R[[s, i]]]), {s, 3}, {i, 1, 2000, 97}]];
Print["max relative residual (at hp) on a subsample: ", res];
