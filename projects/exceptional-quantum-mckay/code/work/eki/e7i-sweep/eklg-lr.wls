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
(* the arguments must be what they claim to be (a malformed argument from the job scripts once gave dd = $Failed, and the run computed garbage) *)
If[! (VectorQ[dd, IntegerQ] && Length[dd] == rk), Print["FAIL  the direction d must be a list of ", rk, " integers (Dynkin labels), got ", dd]; Exit[2]];
If[! (NumericQ[hV] && NumericQ[Tmax] && Tmax > 0 && NumericQ[dtSample] && dtSample > 0 && NumericQ[delta] && delta > 0 && MemberQ[{1, -1}, detourSide]),
  Print["FAIL  malformed arguments: h = ", hV, ", T = ", Tmax, ", dtSample = ", dtSample, ", delta = ", delta, ", detourSide = ", detourSide]; Exit[2]];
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
(* ---------- node-aware root tracking (set at every step by setNodeInfo; empty until then) ---------- *)
ndInfoN = {}; ndInfoHP = {}; ndInfoR = {};
setNodeInfo[nds_, others_] := (ndInfoHP = SetPrecision[nds, hp]; ndInfoN = N[nds];
   ndInfoR = Table[Min[delta, 0.45 Min[Join[Abs[DeleteCases[ndInfoN, c] - c], Abs[N[others] - c]]]], {c, ndInfoN}]);
nearestNodeIdx[uN_] := If[ndInfoN === {}, 0, Module[{i = First[Ordering[Abs[ndInfoN - uN], 1]]}, If[Abs[uN - ndInfoN[[i]]] < ndInfoR[[i]], i, 0]]];
segDist[p_, a_, b_] := Module[{ab = b - a, s}, s = Clip[Re[(p - a) Conjugate[ab]]/Max[Abs[ab]^2, 10^-300], {0, 1}]; Abs[p - (a + s ab)]];
nodeStepBound[u1_, u2_] := If[ndInfoN === {}, Infinity, Module[{a = N[u1], b = N[u2], ds}, ds = Table[segDist[ndInfoN[[i]], a, b] - ndInfoR[[i]], {i, Length[ndInfoN]}];
   Min[Append[Pick[ndInfoR, Thread[ds < 0]], Infinity]]]];
(* w = (L - L')/(u - u_n), L' the partner (nearest other) root: analytic and nonvanishing in the node disc; the candidate whose w continues wPrev *)
wOfC[c_, L_, u_, ni_] := (L - otherLin[c, L])/(u - ndInfoHP[[ni]]);
selNode[c_, u_, ni_, wPrev_] := Module[{ws = Table[wOfC[c, c[[s]], u, ni], {s, Length[c]}], s0}, s0 = First[Ordering[Abs[ws - wPrev], 1]]; {c[[s0]], ws[[s0]]}];
(* tracking of the root along a straight path from u1 (root L1) to u2, in sub-steps <= step (and <= r_n/8 inside the disc of a node), with the
   geometric prediction L^2/L_previous on coarse sub-steps (step >= 1/8), the linear prediction 2L - L_previous on fine ones, and the continuity of
   w inside the node discs.  SAFETY (outside the node discs): a sub-step on which the chosen root moves by more than 3/10 of its distance to the
   nearest other root is not trusted: the whole stretch is re-tracked with half the sub-step (up to six halvings). *)
trackHazards = 0;
retrack[cv_, u1_, u2_, L1_, step0_: delta/4, depth_: 0] := Module[{n, us, R, L = L1, Lp = L1, pred, geo, Lo, other, ok = True, ni, nip = 0, wPrev = None, step, c},
   If[u1 === u2, Return[L1]]; step = Min[step0, nodeStepBound[u1, u2]/8]; geo = (step >= 1/8);
   n = Max[1, Ceiling[Abs[N[u2 - u1]]/step]];
   us = Table[u1 + (u2 - u1) i/n, {i, 1, n}]; R = rootsList[cv, muOf[us]];
   Do[Lo = L; ni = nearestNodeIdx[N[us[[j]]]]; c = R[[All, j]];
      If[ni > 0 && ni == nip && wPrev =!= None,
        {L, wPrev} = selNode[c, us[[j]], ni, wPrev],
        If[geo, pred = L^2/Lp; L = selLog[c, pred], pred = 2 L - Lp; L = selLin[c, pred]];
        wPrev = If[ni > 0, wOfC[c, L, us[[j]], ni], None]];
      nip = ni; Lp = Lo;
      If[ni == 0 && If[geo, logDist[L, Lo] > 0.3 logDist[L, otherLog[c, L]], Abs[L - Lo] > 0.3 Abs[L - otherLin[c, L]]], ok = False; Break[]], {j, n}];
   If[! ok && depth < 6, retrack[cv, u1, u2, L1, step/2, depth + 1], If[! ok, trackHazards++]; L]];
trackAlong[cv_, vs_] := Module[{L = leftRoot[cv, First[vs]], out}, out = {L};
   Do[L = retrack[cv, vs[[j - 1]], vs[[j]], L, delta/2]; AppendTo[out, L], {j, 2, Length[vs]}]; out];
(* ---------- the closed forms of Part B ---------- *)
Gf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
P0cl = Exp[I Pi hV mRay] Gf[-hV, 0]/kS;
nSec = Length[iotaRay];
dPicl[c_] := hV Exp[I Pi (hV - 1) mRay] Sum[toC[tt[[2]]] Exp[I Pi tt[[1]] mRay/kS] Gf[1 - hV, tt[[1]]/kS], {tt, iotaRay[[c]]}]/kS;
predDtOf[dR_] := Sum[(MN . dR)[[c]] dPicl[c], {c, nSec}];        (* d/dt Pi at t = 0 along d: tau = M x, x = t d (root coordinates) *)
predDt = predDtOf[dRoot];

(* ============================== S1  the curve and the singular points at the start ============================== *)
section["S1  the curve along the path and the singular points of the integrand at the start"];
If[TT == 7,
  chk["the characters at t = 0 are those of the orbifold point, u(xi) = (-2, 3, -3, 0, 1, 0, 0), to 1e-40", Max[Abs[uOf7[0] - {-2, 3, -3, 0, 1, 0, 0}]] < 10^-40];
  Module[{cv = curveAt[3/10], a0, pr}, a0 = N[cfPol[[1]] /. Thread[uS -> uOf7[3/10]], hp]; pr = CoefficientList[Expand[Times @@ (mu - cv["a"])], mu];
   chk["A_0(mu; u(X)) = prod over the 56 weights of (mu - e^{<omega,X>}) at t = 3/10, coefficientwise to 1e-40 relative", Length[a0] == Length[pr] && Max[Abs[a0 - pr]/(Abs[pr] + 1)] < 10^-40]];
  Module[{lo = Table[First[Flatten[Position[cfPol[[j]], _?(# =!= 0 &), {1}, 1, Heads -> False]]], {j, 4}], hi = Length /@ cfPol},
   chk["the extreme coefficients of A_0..A_3 are u-independent: (1, -1, 1, -1) at mu^(0, 4, 10, 22) and at mu^(56, 52, 46, 34), so on C_k the root is ~ mu^-k and ~ mu^k with constant 1 at the two ends, for every t",
     lo - 1 == {0, 4, 10, 22} && hi - 1 == {56, 52, 46, 34} && Table[cfPol[[j, lo[[j]]]], {j, 4}] === {1, -1, 1, -1} && Table[cfPol[[j, hi[[j]]]], {j, 4}] === {1, -1, 1, -1}]];
  chk["A_3 = -mu^22 (mu-1)^2 (mu+1)^2 (mu^2+1)^4, independent of u (the poles of Lambda at mu^4 = 1 are fixed)", Expand[Coefficient[PL, Lam, 3] + mu^22 (mu - 1)^2 (mu + 1)^2 (mu^2 + 1)^4] === 0];
  Module[{cv = curveAt[1/10], ms, R, res}, ms = muOf[{-3/2, -1/3 + I/10, 1/5 - I/7, 7/5}]; R = rootsList[cv, ms];
   res = Max[Table[Abs[horner[A3list, ms[[i]]] R[[s, i]]^3 + horner[cv["A2"], ms[[i]]] R[[s, i]]^2 + horner[cv["A1"], ms[[i]]] R[[s, i]] + pcList[cv, {ms[[i]]}][[1]]]/
        (Abs[horner[A3list, ms[[i]]] R[[s, i]]^3] + Abs[pcList[cv, {ms[[i]]}][[1]]]), {s, 3}, {i, 4}]];
   chk["the Aberth-Ehrlich roots solve the cubic at four test points to 1e-40 relative (" <> ToString[aberthIt] <> " iterations, 50 digits)", res < 10^-40];
   ctrl["a perturbed root does not solve the cubic", Module[{i = 1, s = 1, z}, z = R[[s, i]] (1 + 10^-20); Abs[horner[A3list, ms[[i]]] z^3 + horner[cv["A2"], ms[[i]]] z^2 + horner[cv["A1"], ms[[i]]] z + pcList[cv, {ms[[i]]}][[1]]]/(Abs[horner[A3list, ms[[i]]] z^3] + Abs[pcList[cv, {ms[[i]]}][[1]]]) > 10^-30]]]];
t0 = 10^-3;
cv0 = curveAt[t0];
rtsInit = Module[{dl = discCoefInit[cv0], rts},
   rts = mu /. NSolve[Fold[#1 mu + #2 &, 0, Reverse[dl]] == 0, mu, WorkingPrecision -> 50];
   Table[Module[{u = Log[r] - I Pi mRay/kS}, u - 2 Pi I Round[Im[u]/(2 Pi)]], {r, rts}]];
Print["  the discriminant at t0 = 1e-3 has ", Length[rtsInit], " nonzero roots", tm[]];
{nodeInit, bpInit, badClusters} = Module[{rem = rtsInit, nodes = {}, simple = {}, bad = 0},
   While[rem =!= {}, Module[{u = First[rem], rest = Rest[rem], near}, near = Select[rest, Abs[# - u] < 10^-10 &];
     Which[near === {}, AppendTo[simple, u]; rem = rest,
       Length[near] == 1, AppendTo[nodes, (u + First[near])/2]; rem = DeleteCases[rest, First[near]],
       True, bad++; AppendTo[nodes, Mean[Prepend[near, u]]]; rem = Complement[rest, near]]]];
   {nodes, simple, bad}];
Print["  classification at t0: ", Length[nodeInit], " nodes (double roots) and ", Length[bpInit], " simple branch points; clusters of more than two: ", badClusters];
newtonBP[cv_, us_, itmax_: 12] := Module[{u = SetPrecision[us, hp], m, d, step, it = 0, res = Infinity},
   While[it < itmax && res > 10^-40, m = muOf[u]; d = discAll[cv, m]; step = d[[1]]/(m d[[2]]); u = SetPrecision[u - step, hp]; res = Max[Abs[step]]; it++];
   {u, res, it}];
newtonNodes[cv_, cs_, itmax_: 12] := Module[{c = SetPrecision[cs, hp], m, d, du, duu, step, it = 0, res = Infinity, persist},
   While[it < itmax && res > 10^-40, m = muOf[c]; d = discAll[cv, m]; du = m d[[2]]; duu = m d[[2]] + m^2 d[[3]]; step = du/duu; c = SetPrecision[c - step, hp]; res = Max[Abs[step]]; it++];
   m = muOf[c]; d = discAll[cv, m]; persist = Max[Abs[d[[1]]]/d[[4]]];
   {c, res, it, persist}];
newtonAll[cv_, us_, cs_, itmax_: 12] := Module[{u = SetPrecision[us, hpN], c = SetPrecision[cs, hpN], nb = Length[us], m, d, mc, du, duu, stepU, stepC, it = 0, res = Infinity, persist = 0},
   While[it < itmax && res > 10^-14, m = muOfN[Join[u, c]]; d = discAll[cv, m]; mc = Drop[m, nb];
     stepU = Take[d[[1]], nb]/(Take[m, nb] Take[d[[2]], nb]);
     du = mc Drop[d[[2]], nb]; duu = du + mc^2 Drop[d[[3]], nb]; stepC = du/duu;
     u = SetPrecision[u - stepU, hpN]; c = SetPrecision[c - stepC, hpN]; res = Max[Abs[Join[stepU, stepC]]]; persist = Max[Abs[Drop[d[[1]], nb]]/Drop[d[[4]], nb]]; it++];
   {u, c, res, it, persist}];
minDist[us_] := Module[{v = N[us]}, If[Length[v] < 2, Infinity, Min[Table[Abs[v[[i]] - v[[j]]], {i, Length[v]}, {j, i + 1, Length[v]}]]]];
minCross[us_, vs_] := Module[{a = N[us], b = N[vs]}, If[a === {} || b === {}, Infinity, Min[Table[Abs[x - y], {x, a}, {y, b}]]]];
{bp, bpRes, bpIt} = newtonBP[cv0, bpInit];
{nodeU, ndRes, ndIt, ndPersist} = newtonNodes[cv0, nodeInit];
Print["  simple branch points polished: last step ", sf[bpRes], " after ", bpIt, " iterations, min distance ", sf[minDist[bp]], ";  nodes polished: last step ", sf[ndRes], ", |D|/scale at the nodes <= ", sf[ndPersist], ";  min distance node-branch point ", sf[minCross[nodeU, bp]], tm[]];
deg[u_] := Round[Mod[180 (Im[u] + Pi mRay/kS)/Pi, 360, -180], 0.01];
Print["  nodes at arg mu (degrees), Re u: ", Sort[Table[{deg[u], Round[Re[u], 10^-5]}, {u, nodeU}]]];
Print["  simple branch points at arg mu (degrees), Re u: ", Sort[Table[{deg[u], Round[Re[u], 10^-5]}, {u, bp}]]];
chk["the discriminant at t0: every nonzero root is a simple branch point or one of a pair (a node; no larger clusters), " <> If[TT == 6, "fifteen nodes and twelve simple branch points (as in e6lg-lr.wls), ", "2 x nodes + simple = 168, "] <> "the nodes persisting (|D|/scale < 1e-30) and everything polished to 1e-40",
  If[TT == 6, Length[nodeU] == 15 && Length[bp] == 12, 2 Length[nodeU] + Length[bp] == 168] && badClusters == 0 && bpRes < 10^-40 && ndRes < 10^-40 && ndPersist < 10^-30];
chk["the simple branch points are distinct (min distance > 1e-8) and away from the nodes (> 1e-8)", minDist[bp] > 10^-8 && minCross[nodeU, bp] > 10^-8];
zeroU[t_] := Table[Module[{u = SetPrecision[Log[phW[[j]]] + t valW[[j]] - I Pi mRay/kS, hp]}, u - 2 Pi I Round[Im[u]/(2 Pi)]], {j, nWt}];
poleU = Table[Module[{u = I a - I Pi mRay/kS}, u - 2 Pi I Round[Im[u]/(2 Pi)]], {a, poleArgs}];
Print["  Im u of the ", nWt, " zeros of Lambda (constant along the path), in units of pi/", Nw/2, ": ", Sort[Round[Im[zeroU[0]]/(2 Pi/Nw)]], ";  poles at ", Round[Im[poleU]/(2 Pi/Nw)]];
Print["  zeros on the ray Im u = 0 at t = 0: ", Count[Im[zeroU[0]], y_ /; Abs[y] < 10^-10]];
Uof[t_] := 40 + vMax t;          (* the S2 checks need U >= 40: for t != 0 the ends of the sheet carry relative corrections O(u_56 mu) = O(t e^-U) (u_56(xi) = 0), which enter the t-derivative; e6lg-lr.wls used 15 here *)
mkPolyInit[U_] := If[special, Join[{-U, -r0}, Table[r0 Exp[I detourSide phi], {phi, Pi - Pi/12, Pi/12, -Pi/12}], {r0, U}], {-U, -1, 0, 1, U}];
polyV = SetPrecision[mkPolyInit[Uof[t0]], hp];
Print["  initial polygon: ", Length[polyV], " vertices from -U to U, U = ", N[Uof[t0]], If[special, ", with the semicircle of radius " <> ToString[r0, InputForm] <> " " <> If[detourSide == 1, "above", "below"] <> " u = 0", ""]];
If[special, Module[{ins = Select[bp, Abs[#] < r0 &], nin = Select[nodeU, Abs[#] < r0 &], clr = Min[Abs[Abs[N[Join[bp, nodeU]]] - r0]]},
   Print["  inside |u| < r0: ", Length[ins], " simple branch points (max |u| = ", sf[If[ins === {}, 0, Max[Abs[ins]]]], ") and ", Length[nin], " nodes (max |u| = ", sf[If[nin === {}, 0, Max[Abs[nin]]]], ");  min distance of a branch point or node from the circle |u| = r0: ", sf[clr]];
   chk["the detour circle |u| = r0 keeps a clearance of r0/10 from every branch point and node (the nodes inside are harmless: two smooth branches crossing)", clr > r0/10]]];
polyL = trackAlong[cv0, polyV];
Print["  sheet along the initial polygon at t0: right-end root/(cR mu^k) - 1 = ", sf[Abs[Last[polyL]/(cv0["cR"] muOf[Last[polyV]]^kS) - 1]], tm[]];

(* ============================== S2  the period along a polygon ============================== *)
section["S2  the period integral along the polygon: the closed form at t = 0 and the 1-jet of Part B"];
gl16 = Module[{n = 16, xs}, xs = x /. NSolve[LegendreP[n, x] == 0, x, WorkingPrecision -> 50]; {xs, 2/((1 - xs^2) (D[LegendreP[n, x], x] /. x -> xs)^2)}];
(* the integral of Lambda^h du along the polygon vs, panels 1/8, the root tracked sequentially (linear prediction) and the log of (-1)^m Lambda
   continued from logLeft; returns {integral, log at the end point U, Lambda there, number of nodes} *)
panelLen = 1/8;
periodPoly0[cv_, vs_, logLeft_] := Module[{segs, nodes, wts, m, R, n, Lprev, Lprev2, lgPrev, lgs, pred, LE, lE},
   segs = Join @@ Table[Module[{a = vs[[j]], b = vs[[j + 1]], np}, np = Max[1, Ceiling[Abs[N[b - a]]/panelLen]]; Table[{a + (b - a) i/np, a + (b - a) (i + 1)/np}, {i, 0, np - 1}]], {j, Length[vs] - 1}];
   nodes = Join @@ Table[(s[[1]] + s[[2]])/2 + (s[[2]] - s[[1]])/2 gl16[[1]], {s, segs}];
   wts = Join @@ Table[(s[[2]] - s[[1]])/2 gl16[[2]], {s, segs}];
   n = Length[nodes]; m = muOf[nodes]; R = rootsList[cv, m];
   Lprev = (-1)^mRay Exp[SetPrecision[logLeft, hp]]; Lprev2 = Lprev; lgPrev = logLeft; lgs = ConstantArray[0, n];
   Do[Module[{Lj, l, c = R[[All, j]]}, pred = 2 Lprev - Lprev2; Lj = selLin[c, pred];
      If[j > 1 && Abs[Lj - Lprev] > 0.3 Abs[Lj - otherLin[c, Lj]], Lj = retrack[cv, nodes[[j - 1]], nodes[[j]], Lprev, Abs[N[nodes[[j]] - nodes[[j - 1]]]]/8]; denseRefine++];
      l = Log[(-1)^mRay Lj]; l = l + 2 Pi I Round[(Im[lgPrev] - Im[l])/(2 Pi)]; lgs[[j]] = l; Lprev2 = Lprev; Lprev = Lj; lgPrev = l], {j, n}];
   LE = retrack[cv, Last[nodes], Last[vs], Lprev, 1/32];
   lE = Log[(-1)^mRay LE]; lE = lE + 2 Pi I Round[(Im[lgPrev] - Im[lE])/(2 Pi)];
   {Exp[I Pi hV mRay] Total[Exp[hV lgs] wts], lE, LE, n}];
denseRefine = 0;
tails[U_, logLeft_, logRight_] := Exp[I Pi hV mRay] Exp[kS hV U]/(-kS hV) (Exp[hV (logLeft - kS U)] + Exp[hV (logRight - kS U)]);
periodFull0[cv_, vs_, logLeft_] := Module[{pp = periodPoly0[cv, vs, logLeft], U = Re[Last[vs]]}, {pp[[1]] + tails[U, logLeft, pp[[2]]], pp[[2]], pp[[3]], pp[[4]]}];
logLeftOf[cv_, u_, prevLog_] := Module[{l = Log[(-1)^mRay leftRoot[cv, u]]}, If[prevLog === None, l, l + 2 Pi I Round[(Im[prevLog] - Im[l])/(2 Pi)]]];
cvZ = curveAt[0]; logL0 = logLeftOf[cvZ, First[polyV], None];
chk["at t = 0 the left-end log((-1)^m Lambda) is real (the principal branch of 2 cosh(k U))", Abs[Im[logL0]] < 10^-30];
res0 = periodFull0[cvZ, polyV, logL0];
Print["  t = 0: period along the polygon + tails = ", N[res0[[1]], 20], ";  closed form = ", N[P0cl, 20], ";  |ratio - 1| = ", sf[Abs[res0[[1]]/P0cl - 1]], ";  ", res0[[4]], " quadrature nodes", tm[]];
chk["at t = 0 the Gauss-Legendre period along the (detoured) ray with the analytic tails equals the closed form e^{i pi h m} G(-h,0)/k to 1e-20", Abs[res0[[1]]/P0cl - 1] < 10^-20];
chk["at t = 0 the tracked root ends on the mu^k root", Abs[res0[[3]]/(cvZ["cR"] muOf[Last[polyV]]^kS) - 1] < 10^-6];
Module[{ep = 10^-7, cp, cm, rp, rm, cd, alts, devs}, cp = curveAt[ep]; cm = curveAt[-ep];
  rp = periodFull0[cp, polyV, logLeftOf[cp, First[polyV], logL0]]; rm = periodFull0[cm, polyV, logLeftOf[cm, First[polyV], logL0]];
  cd = (rp[[1]] - rm[[1]])/(2 ep);
  Print["  d/dt Pi at t = 0: central difference ", N[cd, 15], ";  closed-form 1-jet along d: ", N[predDt, 15], ";  |ratio - 1| = ", sf[Abs[cd/predDt - 1]], tm[]];
  chk["the t-derivative of the ray period at t = 0 (central difference along the initial contour) equals the directional derivative of the closed-form 1-jet of Part B along d, to 1e-8", Abs[cd/predDt - 1] < 10^-8];
  alts = {RotateLeft[dd], dd + UnitVector[rk, 1], dd + UnitVector[rk, 3], dd + UnitVector[rk, rk]};
  devs = Table[Abs[cd/predDtOf[fw . a] - 1], {a, alts}];
  Print["  |central difference / 1-jet along other directions - 1| for the Dynkin labels ", alts, ": ", sf /@ devs];
  ctrl["the 1-jet along other directions differs from the central difference by more than 1e-4 for at least one of the four alternatives (the derivative check is non-vacuous)", Count[devs, x_ /; x > 10^-4] >= 1]];

(* ============================== S3  the continuation in t ============================== *)
section["S3  the continuation of the contour along the path"];
vZ = Max[Abs[valW]]; Uof[t_] := 40 + (vZ + 2) t;
polyDists[ps0_, vsN0_] := Module[{ps = Developer`ToPackedArray[N[ps0] + 0. I], vsN = Developer`ToPackedArray[N[vsN0] + 0. I], as, bs, ab, pa, s, d, ns, no},
   as = Most[vsN]; bs = Rest[vsN]; ab = bs - as; ns = Length[as]; no = Length[ps];
   pa = ConstantArray[ps, ns] - Transpose[ConstantArray[as, no]];
   s = Clip[Re[Conjugate[ab] pa]/(Max[#, 10^-300] & /@ Abs[ab]^2), {0, 1}]; d = Abs[pa - ab s];
   Min /@ Transpose[d]];
segDistMin[psN_, a_, b_] := If[psN === {}, Infinity, Module[{ab = b - a, s}, s = Clip[Re[(psN - a) Conjugate[ab]]/Max[Abs[ab]^2, 10^-300], {0, 1}]; Min[Abs[psN - (a + s ab)]]]];
nearestPoint[vs_, p_] := Module[{vsN = N[vs], pN = N[p], ds, j, a, b, ab, s},
   ds = Table[segDist[pN, vsN[[i]], vsN[[i + 1]]], {i, Length[vs] - 1}]; j = First[Ordering[ds, 1]];
   a = vs[[j]]; b = vs[[j + 1]]; ab = N[b - a]; s = Clip[Re[(pN - N[a]) Conjugate[ab]]/Max[Abs[ab]^2, 10^-300], {0, 1}];
   {j, a + (b - a) SetPrecision[s, hp]}];
sideOf[ps_, vsN_] := Module[{as = Most[vsN], bs = Rest[vsN], xa, xb, ya, yb, dx, lo, hi},
   xa = Re[as]; xb = Re[bs]; ya = Im[as]; yb = Im[bs]; dx = xb - xa; lo = MapThread[Min, {xa, xb}]; hi = MapThread[Max, {xa, xb}];
   Table[Module[{x = Re[p], y = Im[p], sel, yy}, sel = Boole[Thread[lo <= x]] Boole[Thread[x < hi]]; yy = ya + (yb - ya) (x - xa)/(dx + 10^-300 Boole[Thread[dx == 0]]);
      Mod[Total[sel Boole[Thread[yy > y]]], 2]], {p, ps}]];
insertNear[vs_, p_, reach_, sp_: delta/2, margin_: 4 delta] := Module[{n = Length[vs], pN = N[p], vsN = N[vs], near},
   near = Table[Abs[vsN[[j + 1]] - vsN[[j]]] > sp && segDist[pN, vsN[[j]], vsN[[j + 1]]] < reach, {j, n - 1}];
   If[! (Or @@ near), Return[vs]];
   Join @@ Append[Table[Module[{a = vs[[j]], b = vs[[j + 1]], aN, bN, L, s, s1, s2, np}, If[! near[[j]], {a},
      aN = vsN[[j]]; bN = vsN[[j + 1]]; L = Abs[bN - aN]; s = Clip[Re[(pN - aN) Conjugate[bN - aN]]/L^2, {0, 1}]; s1 = Max[0, s - margin/L]; s2 = Min[1, s + margin/L];
      np = 2 Ceiling[(s2 - s1) L/(2 sp)] + 1;
      Join[{a}, If[s1 > 10^-6, {a + (b - a) SetPrecision[s1, hp]}, {}], Table[a + (b - a) SetPrecision[s1 + (s2 - s1) i/np, hp], {i, 1, np - 1}], If[s2 < 1 - 10^-6, {a + (b - a) SetPrecision[s2, hp]}, {}]]]], {j, n - 1}], {vs[[n]]}]];
(* push the interior vertices within dl of p radially to 1.05 dl -- except where the vertex lies nearly IN LINE with the contour through p (the
   radial direction within 0.3 of the local tangent): a radial push would only slide it along the line, so that an obstacle moving along a
   straight stretch of the contour (a zero of Lambda leaving the ray's special point along the real axis) could never be cleared; there the
   vertex is pushed PERPENDICULAR to the contour, to the side away from the obstacle (sideP = 1: the obstacle lies below the contour, i.e. on
   its right-hand side, as found at the previous step; sideP = 0: above) *)
pushFrom[vs_, p_, dl_, sideP_: None] := Module[{moved = 0, out},
   out = Table[Module[{v = vs[[j]], r, tg, rd, nrm}, r = Abs[N[v - p]];
      Which[r >= dl || j == 1 || j == Length[vs], v,
        sideP =!= None && r >= 10^-12 && (tg = N[vs[[j + 1]] - vs[[j - 1]]]; Abs[tg] > 10^-12) && (tg = tg/Abs[tg]; rd = N[v - p]/r; Abs[Im[rd Conjugate[tg]]] < 0.3),
          moved++; nrm = If[sideP == 1, I tg, -I tg]; SetPrecision[v + 1.05 dl nrm, hp],
        r < 10^-12, moved++; Print["    WARNING: a vertex sits on a singular point at u = ", N[p, 6], "; displaced perpendicular to the contour"];
          Module[{dir = N[vs[[j + 1]] - vs[[j - 1]]]}, If[Abs[dir] < 10^-12, dir = 1.]; SetPrecision[v + I 1.05 dl dir/Abs[dir], hp]],
        True, moved++; SetPrecision[p + (v - p) (1.05 dl/r), hp]]], {j, Length[vs]}];
   {out, moved}];
straighten[vs_, Ls_, obsN_] := Module[{keep = ConstantArray[True, Length[vs]], vsN = N[vs], nf = Nearest[obsN], prev = 1},
   Do[If[segDist[vsN[[j]], vsN[[prev]], vsN[[j + 1]]] < delta/20 && Abs[vsN[[j + 1]] - vsN[[prev]]] < 10 && Abs[First[nf[vsN[[j]], 1]] - vsN[[j]]] > 3 delta, keep[[j]] = False, prev = j], {j, 2, Length[vs] - 1}];
   {Pick[vs, keep], Pick[Ls, keep]}];
retrackChunked[cv_, u1_, u2_, L1_, step_] := Module[{n, L = L1, pts}, If[u1 === u2, Return[L1]]; n = Max[1, Ceiling[Abs[N[u2 - u1]]/(8 step)]];
   pts = Table[u1 + (u2 - u1) i/n, {i, 0, n}]; Do[L = retrack[cv, pts[[i]], pts[[i + 1]], L, step], {i, n}]; L];
sheetsAfterInsert[cv_, vs_, vsOld_, LsOld_] := Module[{asc = AssociationThread[vsOld -> LsOld], L, prevV, prevL},
   prevV = First[vs]; prevL = Lookup[asc, Key[prevV]];
   Table[L = Lookup[asc, Key[v], None]; If[L === None, L = retrack[cv, prevV, v, prevL]]; prevV = v; prevL = L; L, {v, vs}]];
(* THE DENSE TRACKING ALONG THE POLYGON from the canonical left end: sub-steps 1/8 with the geometric predictor on segments farther than 3 delta
   from every singular point, sub-steps 1/128 (and <= r_n/8 near nodes) with the linear predictor, the node rule and the hazard re-tracking
   elsewhere.  Returns {the roots at the vertices, the points, their roots, the index of each vertex in the points}. *)
trackAlongDense[cv_, vs_, singN_] := Module[{vsN = N[vs], nseg, modes, nps, pts, idx, R, niList, n, L, Lp, wPrev = None, nip = 0, roots, geoFlags},
   nseg = Length[vs] - 1;
   modes = Table[segDistMin[singN, vsN[[j]], vsN[[j + 1]]] >= 3 delta, {j, nseg}];
   nps = Table[Module[{len = Abs[vsN[[j + 1]] - vsN[[j]]]}, If[modes[[j]], Max[1, Ceiling[8 len]], Max[8, Ceiling[len/Min[1/128, nodeStepBound[vs[[j]], vs[[j + 1]]]/8]]]]], {j, nseg}];
   pts = Join[{First[vs]}, Join @@ Table[Table[vs[[j]] + (vs[[j + 1]] - vs[[j]]) i/nps[[j]], {i, 1, nps[[j]]}], {j, nseg}]];
   idx = Prepend[1 + Accumulate[nps], 1];
   geoFlags = Join[{False}, Join @@ Table[ConstantArray[modes[[j]], nps[[j]]], {j, nseg}]];
   n = Length[pts]; R = rootsList[cv, muOf[pts]]; niList = nearestNodeIdx /@ N[pts];
   L = leftRoot[cv, First[vs]]; Lp = L; roots = ConstantArray[L, n];
   Do[Module[{Lj, c = R[[All, j]], ni = niList[[j]], geo = geoFlags[[j]], pred, sw = (geoFlags[[j]] =!= geoFlags[[j - 1]]), gap = Abs[N[pts[[j]] - pts[[j - 1]]]]},
      Which[ni > 0 && ni == nip && wPrev =!= None,
         {Lj, wPrev} = selNode[c, pts[[j]], ni, wPrev],
        ni > 0,
         Lj = retrack[cv, pts[[j - 1]], pts[[j]], L, ndInfoR[[ni]]/8]; wPrev = wOfC[c, Lj, pts[[j]], ni],
        geo,
         pred = If[sw, L, L^2/Lp]; Lj = selLog[c, pred];
         If[logDist[Lj, L] > 0.3 logDist[Lj, otherLog[c, Lj]], Lj = retrack[cv, pts[[j - 1]], pts[[j]], L, gap/8]; denseRefine++]; wPrev = None,
        True,
         pred = If[sw, L, 2 L - Lp]; Lj = selLin[c, pred];
         If[Abs[Lj - L] > 0.3 Abs[Lj - otherLin[c, Lj]], Lj = retrack[cv, pts[[j - 1]], pts[[j]], L, gap/8]; denseRefine++]; wPrev = None];
      nip = ni; Lp = L; L = Lj; roots[[j]] = L], {j, 2, n}];
   {roots[[idx]], pts, roots, idx}];
(* THE SHEET TEST of a zero z near the contour: the root carried from the dense tracking to the polygon point q nearest to z, then to z along the
   straight leg and two legs offset by dl/2; the three must agree and none may trigger the tracking safety; z is on the contour's sheet iff the
   root vanishes there (|L| below half the smallest modulus of the other roots at z).  "on", "off" or "ambiguous". *)
robustOnSheetAt[cv_, z_, vs_, dense_, dl_, jq_, q_] := Module[{pts = dense[[2]], roots = dense[[3]], idx = dense[[4]], i0, i1, k, L0, m, other, hz, legs, res, L, dir},
   i0 = idx[[jq]]; i1 = idx[[jq + 1]];
   k = i0 - 1 + First[Ordering[Abs[N[pts[[i0 ;; i1]]] - N[q]], 1]];
   L0 = retrack[cv, pts[[k]], q, roots[[k]], Min[delta/16, dl/8]];
   m = muOf[{z}]; other = otherAtZero[cv, m[[1]]];
   dir = I N[z - q]/Max[Abs[N[z - q]], 10^-30];
   legs = {{q, z}, {q, q + dl dir/2, z + dl dir/2, z}, {q, q - dl dir/2, z - dl dir/2, z}};
   res = Table[hz = trackHazards; L = L0; Do[L = retrackChunked[cv, leg[[l]], leg[[l + 1]], L, dl/8], {l, Length[leg] - 1}]; {If[Abs[L] < other/2, "on", "off"], trackHazards - hz}, {leg, legs}];
   If[Length[Union[res[[All, 1]]]] == 1 && Total[res[[All, 2]]] == 0, res[[1, 1]], "ambiguous"]];
robustOnSheet[cv_, z_, vs_, dense_, dl_] := Module[{jq, q}, {jq, q} = nearestPoint[vs, z]; robustOnSheetAt[cv, z, vs, dense, dl, jq, q]];
robustOnSheetAll[cv_, z_, vs_, dense_, dl_] := Module[{vsN = N[vs], zN = N[z], feet, tested = {}, verdicts = {}},
   feet = Table[Module[{a = vsN[[j]], b = vsN[[j + 1]], ab, s}, ab = b - a; s = Clip[Re[(zN - a) Conjugate[ab]]/Max[Abs[ab]^2, 10^-300], {0, 1}]; {j, a + s ab, Abs[zN - (a + s ab)], s}], {j, Length[vs] - 1}];
   feet = SortBy[Select[feet, #[[3]] < 2 delta &], #[[3]] &];
   Do[If[! (Or @@ Table[Abs[f[[2]] - tq] < dl/2, {tq, tested}]),
      AppendTo[tested, f[[2]]]; AppendTo[verdicts, robustOnSheetAt[cv, z, vs, dense, dl, f[[1]], vs[[f[[1]]]] + (vs[[f[[1]] + 1]] - vs[[f[[1]]]]) SetPrecision[f[[4]], hp]]]], {f, feet}];
   Which[verdicts === {}, robustOnSheet[cv, z, vs, dense, dl], MemberQ[verdicts, "on"], "on", MemberQ[verdicts, "ambiguous"], "ambiguous", True, "off"]];
(* ---------- THE PERIOD ALONG THE POLYGON: adaptive Gauss-Legendre panels of length panelScale x min(1/2, d/2), d the segment's distance to the
   nearest point of quadSingN; panelScale = 1/2 gives the convergence check ---------- *)
quadSingN = {}; panelScale = 1;
quadNodes[vs_] := Module[{vsN = N[vs], nseg = Length[vs] - 1, nodes, wts, first, nps},
   nps = Table[Module[{len = Abs[vsN[[j + 1]] - vsN[[j]]], d, lp}, d = segDistMin[quadSingN, vsN[[j]], vsN[[j + 1]]]; lp = panelScale Min[1/2, Max[d/2, 10^-4]]; Max[1, Ceiling[len/lp]]], {j, nseg}];
   nodes = Join @@ Table[Module[{a = vs[[j]], b = vs[[j + 1]], np = nps[[j]]}, Join @@ Table[a + (b - a) (2 i + 1)/(2 np) + (b - a)/(2 np) gl16[[1]], {i, 0, np - 1}]], {j, nseg}];
   wts = Join @@ Table[Module[{a = vs[[j]], b = vs[[j + 1]], np = nps[[j]]}, Join @@ Table[(b - a)/(2 np) gl16[[2]], {i, 0, np - 1}]], {j, nseg}];
   first = Prepend[1 + 16 Accumulate[nps], 1];
   {nodes, wts, first}];
periodPoly[cv_, vs_, logLeft_] := Module[{nodes, wts, first, R, n, Lprev, Lprev2, lgPrev, lgs, pred, LE, lE, Lsel, niList, nip = 0, wPrev = None, ni, geo},
   {nodes, wts, first} = quadNodes[vs];
   n = Length[nodes]; R = rootsList[cv, muOf[nodes]]; niList = nearestNodeIdx /@ N[nodes];
   Lprev = (-1)^mRay Exp[SetPrecision[logLeft, hp]]; Lprev2 = Lprev; lgPrev = logLeft; lgs = ConstantArray[0, n]; Lsel = ConstantArray[0, n];
   Do[Module[{Lj, l, c = R[[All, j]], gap = If[j > 1, Abs[N[nodes[[j]] - nodes[[j - 1]]]], 0]}, ni = niList[[j]]; geo = gap >= 1/32;
      Which[ni > 0 && ni == nip && wPrev =!= None,
         {Lj, wPrev} = selNode[c, nodes[[j]], ni, wPrev],
        ni > 0,
         Lj = retrack[cv, If[j > 1, nodes[[j - 1]], First[vs]], nodes[[j]], Lprev, ndInfoR[[ni]]/8]; denseRefine++; wPrev = wOfC[c, Lj, nodes[[j]], ni],
        geo,
         pred = Lprev^2/Lprev2; Lj = selLog[c, pred];
         If[logDist[Lj, Lprev] > 0.3 logDist[Lj, otherLog[c, Lj]], Lj = retrack[cv, nodes[[j - 1]], nodes[[j]], Lprev, gap/8]; denseRefine++]; wPrev = None,
        True,
         pred = 2 Lprev - Lprev2; Lj = selLin[c, pred];
         If[j > 1 && Abs[Lj - Lprev] > 0.3 Abs[Lj - otherLin[c, Lj]], Lj = retrack[cv, nodes[[j - 1]], nodes[[j]], Lprev, gap/8]; denseRefine++]; wPrev = None];
      nip = ni;
      l = Log[(-1)^mRay Lj]; l = l + 2 Pi I Round[(Im[lgPrev] - Im[l])/(2 Pi)]; lgs[[j]] = l; Lsel[[j]] = Lj; Lprev2 = Lprev; Lprev = Lj; lgPrev = l], {j, n}];
   LE = retrack[cv, Last[nodes], Last[vs], Lprev, 1/32];
   lE = Log[(-1)^mRay LE]; lE = lE + 2 Pi I Round[(Im[lgPrev] - Im[lE])/(2 Pi)];
   {Exp[I Pi hV mRay] Total[Exp[hV lgs] wts], lE, LE, n, Lsel, nodes}];
periodFull[cv_, vs_, logLeft_] := Module[{pp = periodPoly[cv, vs, logLeft], U = Re[Last[vs]]}, {pp[[1]] + tails[U, logLeft, pp[[2]]], pp[[2]], pp[[3]], pp[[4]]}];
(* the same integral with an INDEPENDENT sheet assignment, restarted on every segment from the dense-tracking root at its start vertex *)
periodPolyB[cv_, vs_, LsV_, logLeft_, LselA_] := Module[{nodes, wts, first, R, n, lgPrev = logLeft, lgs, niList, nDiff = 0, firstDiff = None, LE, lE, Lprev, Lprev2, nip, wPrev, ni, geo},
   {nodes, wts, first} = quadNodes[vs];
   n = Length[nodes]; R = rootsList[cv, muOf[nodes]]; niList = nearestNodeIdx /@ N[nodes]; lgs = ConstantArray[0, n];
   Do[Lprev = LsV[[s]]; Lprev2 = Lprev; nip = 0; wPrev = None;
      Do[Module[{Lj, l, c = R[[All, j]], prevPt = If[j == first[[s]], vs[[s]], nodes[[j - 1]]], gap}, gap = Abs[N[nodes[[j]] - prevPt]]; ni = niList[[j]]; geo = j > first[[s]] && gap >= 1/32;
         Which[ni > 0 && ni == nip && wPrev =!= None,
            {Lj, wPrev} = selNode[c, nodes[[j]], ni, wPrev],
           ni > 0, Lj = retrack[cv, prevPt, nodes[[j]], Lprev, ndInfoR[[ni]]/8]; wPrev = wOfC[c, Lj, nodes[[j]], ni],
           geo, Lj = selLog[c, Lprev^2/Lprev2];
            If[logDist[Lj, Lprev] > 0.3 logDist[Lj, otherLog[c, Lj]], Lj = retrack[cv, prevPt, nodes[[j]], Lprev, gap/8]]; wPrev = None,
           True, Lj = selLin[c, 2 Lprev - Lprev2];
            If[Abs[Lj - Lprev] > 0.3 Abs[Lj - otherLin[c, Lj]], Lj = retrack[cv, prevPt, nodes[[j]], Lprev, gap/8]]; wPrev = None];
         nip = ni;
         If[Abs[Lj - LselA[[j]]] > 10^-12 Max[Abs[Lj], Abs[LselA[[j]]]], nDiff++; If[firstDiff === None, firstDiff = {j, N[nodes[[j]], 8]}]];
         l = Log[(-1)^mRay Lj]; l = l + 2 Pi I Round[(Im[lgPrev] - Im[l])/(2 Pi)]; lgs[[j]] = l; lgPrev = l; Lprev2 = Lprev; Lprev = Lj], {j, first[[s]], first[[s + 1]] - 1}], {s, Length[vs] - 1}];
   LE = retrack[cv, Last[nodes], Last[vs], Lprev, 1/32]; lE = Log[(-1)^mRay LE]; lE = lE + 2 Pi I Round[(Im[lgPrev] - Im[lE])/(2 Pi)];
   {Exp[I Pi hV mRay] Total[Exp[hV lgs] wts], lE, nDiff, firstDiff}];
timing = <||>; addT[key_, dt_] := (timing[key] = Lookup[timing, key, 0] + dt);
clearanceOf[pN_, othersN_] := Min[delta, 0.45 Min[Append[Abs[othersN - pN], Infinity]]];
(* ---------- ONE STEP OF THE CONTINUATION ----------
   from (t, polygon vs0, sheets Ls0, singular points with their previous positions for the predictor, the zero statuses zst0) to t + dt.
   ZERO STATUSES (zst: index -> status): none = untested, an obstacle;  "on" = on the contour's sheet: an obstacle;  "off" = TRANSPARENT (on the
   other sheet at the part of the contour nearest to it): not pushed, exempt from the crossing and parity guards, and RE-VERIFIED AT EVERY STEP
   from its current nearest polygon point (the contour may have been deformed around a branch point, where the sheets are exchanged): a zero
   found on the sheet becomes "on" and the step FAILS (the retry treats it as an obstacle).  An untested zero is tested when it comes into
   CONTACT with the contour (within 1.5 x its push clearance).  Statuses are forgotten beyond 4 delta.  A transparent zero limits the step so
   that it moves by less than half its clearance per step (it cannot jump across a finger of the contour).
   GUARDS: every guarded point (branch points, poles, zeros not "off") moved by less than half its distance to the old polygon (crossing guard)
   and stayed on its side of the contour (parity guard).
   Returns {"ok", vs, Ls, bp, nd, logLeft, nObs, nPush, newtonIt, dtNext, zst, limiter} or {"fail", reason, zst}. *)
stepTo[tOld_, dt_, vs0_, Ls0_, bpCur_, bpPrev_, bpPrev2_, ndCur_, ndPrev_, ndPrev2_, dtPrev_, dtPrev2_, logLeftOld_, zst0_] := Module[{tNew = tOld + dt, cv, pred, bpNew, bres, bit, ndNew, npers, vs = vs0, Ls = Ls0, zs, zsOld, poles, cand, obs, obsAll, iter = 0, moved = 0, nPush = 0, U, T1, dOld, disp, dtNext, nb, distZ, zst, offK, gz, guardedZ, limiter, singN, dls, sideBefore, sideAfter, vW, bpp, failZ = None, densePre = None},
   T1 = AbsoluteTime[]; cv = curveAt[tNew]; addT["curve", AbsoluteTime[] - T1];
   pred = Function[{u0, u1, u2}, Module[{v1 = (u0 - u1)/dtPrev, v2 = (u1 - u2)/dtPrev2, a}, a = 2 (v1 - v2)/(dtPrev + dtPrev2); u0 + dt (v1 + (dtPrev/2) a) + dt^2 a/2]];
   T1 = AbsoluteTime[]; {bpNew, ndNew, bres, bit, npers} = newtonAll[cv, pred[bpCur, bpPrev, bpPrev2], pred[ndCur, ndPrev, ndPrev2], 8]; addT["newton", AbsoluteTime[] - T1];
   If[bres > 10^-12, Return[{"fail", "Newton on the singular points of the discriminant did not converge (last step " <> sf[bres] <> ")", zst0}]];
   If[npers > 10^-24, Return[{"fail", "a node no longer persists: |D|/scale = " <> sf[npers], zst0}]];
   If[minDist[bpNew] < 10^-8 || minCross[bpNew, ndNew] < 10^-8 || minDist[ndNew] < 10^-8, Return[{"fail", "two singular points of the discriminant coincide", zst0}]];
   T1 = AbsoluteTime[];
   vW = Join[valW, valW, valW]; zs = Join @@ Table[zeroU[tNew] + 2 Pi I n, {n, -1, 1}]; zsOld = zs - dt vW; nb = Length[bpNew]; poles = Join @@ Table[poleU + 2 Pi I n, {n, -1, 1}];
   bpp = N[Join[bpNew, poles]]; setNodeInfo[ndNew, Join[bpNew, poles]];
   (* statuses are forgotten beyond 4 delta; the crossing guard for the branch points and the non-transparent zeros *)
   distZ = polyDists[N[zs], N[vs0]]; zst = KeySelect[zst0, distZ[[#]] < 4 delta &];
   offK = Keys[Select[zst, # === "off" &]]; guardedZ = Complement[Range[Length[zs]], offK];
   disp = N[Abs[Join[bpNew - bpCur, dt vW[[guardedZ]]]]];
   dOld = polyDists[N[Join[bpCur, zsOld[[guardedZ]]]], N[vs0]];
   If[Or @@ Thread[disp > dOld/2], Module[{w = First[Flatten[Position[Thread[disp > dOld/2], True]]]},
     Return[{"fail", "a singular point moved by more than half its distance to the contour (crossing guard): " <> If[w <= nb, "branch point " <> ToString[N[bpNew[[w]], 6]], "zero " <> ToString[guardedZ[[w - nb]]] <> " at " <> ToString[N[zs[[guardedZ[[w - nb]]]], 6]]] <> ", distance " <> sf[dOld[[w]]] <> ", moved " <> sf[disp[[w]]], zst}]]];
   addT["guard", AbsoluteTime[] - T1];
   T1 = AbsoluteTime[]; Module[{R = rootsList[cv, muOf[vs]]}, Ls = Table[selLog[R[[All, j]], Ls[[j]]], {j, Length[vs]}]]; addT["vertexroots", AbsoluteTime[] - T1];
   T1 = AbsoluteTime[];
   obsAll = Join[bpNew, zs, poles]; singN = N[Join[obsAll, ndNew]];
   (* the obstacles within 3 delta: branch points, poles and the non-transparent zeros; vertices at spacing delta/2 near them *)
   cand = Join[Pick[Join[bpNew, poles], Thread[polyDists[bpp, N[vs]] < 3 delta]], zs[[Select[guardedZ, distZ[[#]] < 3 delta &]]]];
   If[cand =!= {}, Do[vs = insertNear[vs, o, 3 delta], {o, cand}]; If[Length[vs] > Length[Ls], Ls = sheetsAfterInsert[cv, vs, vs0, Ls]]];
   obs = cand;
   (* the side of every obstacle relative to the contour at the previous step (its old position against the old polygon), for the pushes *)
   obsSide = Module[{oldOf = AssociationThread[Join[bpNew, poles, zs], Join[bpCur, poles, zsOld]]}, If[obs === {}, {}, sideOf[N[Lookup[oldOf, obs]], N[vs0]]]];
   dls = Table[clearanceOf[N[o], N[DeleteCases[obs, o]]], {o, obs}];
   (* CONTACT TESTS: an untested zero of the obstacles within 1.5 dl of the polygon *)
   Do[Module[{z = zs[[j]], i, dl, verdict, near},
      i = First[FirstPosition[obs, z]]; dl = dls[[i]];
      If[distZ[[j]] < 1.5 dl,
       If[densePre === None, densePre = trackAlongDense[cv, vs, singN]];
       near = Module[{oth = DeleteCases[obs, z]}, If[oth === {}, {Infinity, None}, Module[{k = First[Ordering[Abs[N[oth] - N[z]], 1]]}, {Abs[N[oth[[k]] - z]], N[oth[[k]], 5]}]]];
       verdict = robustOnSheet[cv, z, vs, densePre, dl];
       Print["    [contact] t = ", N[tNew, 6], ": zero ", j, " at ", N[z, 5], " (distance ", sf[distZ[[j]]], " to the contour, clearance ", sf[dl], ", nearest other obstacle at ", sf[near[[1]]], "): the zero is ", verdict, " the contour's sheet",
         Switch[verdict, "off", " -> transparent", "on", " -> an obstacle", _, " -> kept as an obstacle, to be tested again"], tm[]];
       Which[verdict === "off", zst[j] = "off"; obs = Delete[obs, i]; dls = Table[clearanceOf[N[o], N[DeleteCases[obs, o]]], {o, obs}],
             verdict === "on", zst[j] = "on"]]],
    {j, Select[guardedZ, ! KeyExistsQ[zst, #] && MemberQ[obs, zs[[#]]] &]}];
   offK = Keys[Select[zst, # === "off" &]]; gz = Complement[Range[Length[zs]], offK];
   (* PINCHED obstacles (another obstacle closer than 2 delta): the push clearance dl is below delta, so the vertices within 2 dl of them must be
      spaced at dl/2 *)
   Module[{vsBefore = vs}, Do[If[dls[[i]] < delta, vs = insertNear[vs, obs[[i]], 2 dls[[i]], dls[[i]]/2, 2 dls[[i]]]], {i, Length[obs]}];
    If[Length[vs] > Length[vsBefore], Ls = sheetsAfterInsert[cv, vs, vsBefore, Ls]]];
   addT["insert", AbsoluteTime[] - T1]; T1 = AbsoluteTime[];
   If[obs =!= {},
    While[iter < 8, iter++; moved = 0;
     Do[Module[{vsN, mv}, {vsN, mv} = pushFrom[vs, obs[[i]], dls[[i]], obsSide[[i]]];
        If[mv > 0, Ls = Table[If[vsN[[j]] === vs[[j]], Ls[[j]], retrack[cv, vs[[j]], vsN[[j]], Ls[[j]]]], {j, Length[vs]}]; vs = vsN; moved += mv]], {i, Length[obs]}];
     nPush += moved; If[moved == 0, Break[]]];
    If[moved > 0, Return[{"fail", "the pushes did not settle in 8 rounds (two singular points pinching the contour?)", zst}]]];
   addT["push", AbsoluteTime[] - T1]; T1 = AbsoluteTime[];
   U = Uof[tNew];
   If[Max[Abs[Re[N[Join[obsAll, ndNew]]]]] > U - 5, Return[{"fail", "a singular point approaches the end of the contour: increase the speed bound", zst}]];
   If[Re[Last[vs]] < U, vs[[-1]] = SetPrecision[U, hp]; vs[[1]] = SetPrecision[-U, hp]; Ls[[1]] = leftRoot[cv, vs[[1]]]; Ls[[-1]] = rightRoot[cv, vs[[-1]]]];
   {vs, Ls} = straighten[vs, Ls, N[Join[bpNew, poles, zs[[gz]]]]];
   (* PARITY GUARD: the guarded points are on the same side of the contour as before the step *)
   sideBefore = sideOf[N[Join[bpCur, poles, zsOld[[gz]]]], N[vs0]]; sideAfter = sideOf[N[Join[bpNew, poles, zs[[gz]]]], N[vs]];
   If[sideBefore =!= sideAfter, Module[{w = First[Flatten[Position[MapThread[UnsameQ, {sideBefore, sideAfter}], True]]], np = Length[poles]},
     Return[{"fail", "an obstacle changed side of the contour during the deformation (parity guard): " <> Which[w <= nb, "branch point " <> ToString[N[bpNew[[w]], 6]], w <= nb + np, "pole " <> ToString[N[poles[[w - nb]], 6]], True, "zero " <> ToString[gz[[w - nb - np]]] <> " at " <> ToString[N[zs[[gz[[w - nb - np]]]], 6]]], zst}]]];
   (* RE-VERIFICATION of the transparent zeros on the final polygon of the step *)
   If[offK =!= {}, Module[{dense, othersN = N[Join[bpNew, poles, zs[[gz]]]], nearK},
     (* only the transparent zeros within 2 delta of the new contour need the re-verification: a farther one moves by less than half its
        clearance (< delta/2) per step and is re-verified before it can reach the contour *)
     nearK = Select[offK, polyDists[{N[zs[[#]]]}, N[vs]][[1]] < 2 delta &];
     If[nearK =!= {}, dense = trackAlongDense[cv, vs, singN]];
     Do[Module[{dlz = clearanceOf[N[zs[[j]]], othersN], verdict}, verdict = robustOnSheetAll[cv, zs[[j]], vs, dense, dlz];
        If[verdict =!= "off", zst[j] = "on"; failZ = j;
         Print["    [contact] t = ", N[tNew, 6], ": the transparent zero ", j, " at ", N[zs[[j]], 5], " is now ", verdict, " the contour's sheet at a nearby part of the contour (distance ", sf[polyDists[{N[zs[[j]]]}, N[vs]][[1]]], ", clearance ", sf[dlz], "): it becomes an obstacle and the step is repeated", tm[]]]], {j, nearK}]]];
   If[failZ =!= None, Return[{"fail", "a transparent zero met the contour on its sheet: zero " <> ToString[failZ] <> " at " <> ToString[N[zs[[failZ]], 6]], zst}]];
   (* the next step: for every branch point and non-transparent zero, half its distance to the new polygon over its speed; for every transparent
      zero, half its clearance over its speed *)
   Module[{dNew, obsT, obsSpd, rates, othersN = N[Join[bpNew, poles, zs[[gz]]]]},
    obsT = Join[bpNew, zs[[gz]], zs[[offK]]];
    obsSpd = Join[If[dt > 0, Take[disp, nb]/dt, ConstantArray[0, nb]], Abs[vW[[gz]]], Abs[vW[[offK]]]];
    dNew = Join[polyDists[N[Join[bpNew, zs[[gz]]]], N[vs]], Table[clearanceOf[N[zs[[j]]], othersN], {j, offK}]];
    rates = MapThread[(#1/2)/Max[#2, 10^-3] &, {dNew, obsSpd}];
    dtNext = 0.8 Min[rates];
    limiter = Module[{i = First[Ordering[rates, 1]], o, others, near, ng = Length[gz]},
      o = obsT[[i]]; others = DeleteCases[obs, o]; near = If[others === {}, {Infinity, None}, Module[{k = First[Ordering[Abs[N[others] - N[o]], 1]]}, {Abs[N[others[[k]] - o]], N[others[[k]], 6]}]];
      {Which[i <= nb, "bp", i <= nb + ng, "zero " <> ToString[gz[[i - nb]]] <> " (" <> Lookup[zst, gz[[i - nb]], "untested"] <> ")", True, "transparent zero " <> ToString[offK[[i - nb - ng]]]], N[o, 6], dNew[[i]], obsSpd[[i]], near, Length[obs]}]];
   addT["rest", AbsoluteTime[] - T1];
   {"ok", vs, Ls, bpNew, ndNew, logLeftOf[cv, First[vs], logLeftOld], Length[obs], nPush, bit, dtNext, zst, limiter}];
sampleTimes = DeleteDuplicates[Join[{t0}, Select[Table[j dtSample, {j, 1, Ceiling[Tmax/dtSample]}], # <= Tmax &], {Tmax}]];
tCur = t0; bpCur = bp; bpPrev = bp; bpPrev2 = bp; ndCur = nodeU; ndPrev = nodeU; ndPrev2 = nodeU; dtPrev = 1; dtPrev2 = 1;
polesAll = Join @@ Table[poleU + 2 Pi I n, {n, -1, 1}];
setNodeInfo[nodeU, Join[bp, polesAll]];
vsCur = SetPrecision[mkPolyInit[Uof[t0]], hp];                       (* the initial polygon with the contour half-length of S3 *)
logLeftCur = logLeftOf[cv0, First[vsCur], logL0];
Module[{zs0 = Join @@ Table[zeroU[t0] + 2 Pi I n, {n, -1, 1}], singN, dense, dz, bpp},
  singN = N[Join[bp, zs0, polesAll, nodeU]]; dense = trackAlongDense[cv0, vsCur, singN]; LsCur = dense[[1]];
  Print["  initial polygon of S3: ", Length[vsCur], " vertices, U = ", N[Uof[t0]], ";  right end of the tracked sheet: ", sf[Abs[Last[LsCur]/(cv0["cR"] muOf[Last[vsCur]]^kS) - 1]]];
  (* the zeros in contact with the initial contour (for an odd ray, the zero of the other sheet at the clean point) are tested at once *)
  zstCur = <||>; bpp = N[Join[bp, polesAll]]; dz = polyDists[N[zs0], N[vsCur]];
  Do[Module[{dl = clearanceOf[N[zs0[[j]]], bpp], verdict},
     If[dz[[j]] < 1.5 dl, verdict = robustOnSheet[cv0, zs0[[j]], vsCur, dense, dl];
      Print["  zero ", j, " at ", N[zs0[[j]], 5], " is in contact with the initial contour (distance ", sf[dz[[j]]], "): ", verdict, " the contour's sheet", If[verdict === "off", " -> transparent", ""]];
      Which[verdict === "off", zstCur[j] = "off", verdict === "on", zstCur[j] = "on"]]], {j, Length[zs0]}]];
Print["  initial zero statuses: ", zstCur];
samples = {}; nSteps = 0; nRetry = 0; failure = None; failTally = <||>; maxVerts = Length[vsCur]; maxObs = 0; totPush = 0; totNewton = 0; worstTrack = 0; worstQuad = 0;
dtBase = delta/(2 vMax); dtCap = 1/(2 vMax); dtNextCur = dtBase;
(* CHECKPOINT: after every sample the whole state of the continuation is saved; a run with the same parameters resumes from the last sample
   (a cluster job that hit its time limit is simply submitted again).  The samples before the checkpoint are kept, the later ones recomputed. *)
ckptFile = dataDir <> If[TT == 6, "/e6lg-lr-k" <> ToString[mRay], "/e7lg-lr-r" <> ToString[rayArg]] <> tag <> "-ckpt.m";
ckptKey = {TT, rayArg, dd, Tmax, hV, dtSample, delta, detourSide, hp};
ckptVars := {tCur, vsCur, LsCur, bpCur, bpPrev, bpPrev2, ndCur, ndPrev, ndPrev2, dtPrev, dtPrev2, logLeftCur, zstCur, dtNextCur, samples, nSteps, nRetry, failTally, maxVerts, maxObs, totPush, totNewton, worstTrack, worstQuad};
saveCkpt[] := Put[<|"key" -> ckptKey, "state" -> ckptVars|>, ckptFile];
tResume = t0;
If[FileExistsQ[ckptFile], Module[{ck = Get[ckptFile]},
   If[AssociationQ[ck] && ck["key"] === ckptKey,
    {tCur, vsCur, LsCur, bpCur, bpPrev, bpPrev2, ndCur, ndPrev, ndPrev2, dtPrev, dtPrev2, logLeftCur, zstCur, dtNextCur, samples, nSteps, nRetry, failTally, maxVerts, maxObs, totPush, totNewton, worstTrack, worstQuad} = ck["state"];
    setNodeInfo[ndCur, Join[bpCur, polesAll]]; tResume = tCur;
    Print["  RESUMED from the checkpoint ", ckptFile, " at t = ", N[tCur, 8], " (", Length[samples], " samples, ", nSteps, " steps so far)"],
    Print["  a checkpoint file with other parameters exists (", ckptFile, "): ignored, starting from t0"]]]];
Do[If[tResume > t0 && ts <= tResume + 10^-12, Continue[]]; Module[{tTarget = ts, dt, tries},
   While[tCur < tTarget && failure === None,
    dt = Min[Max[dtBase/64, Min[dtNextCur, dtCap]], 2 dtPrev, tTarget - tCur]; tries = 0;
    While[True,
     Module[{r = stepTo[tCur, dt, vsCur, LsCur, bpCur, bpPrev, bpPrev2, ndCur, ndPrev, ndPrev2, dtPrev, dtPrev2, logLeftCur, zstCur]},
      If[r[[1]] === "ok",
       bpPrev2 = bpPrev; ndPrev2 = ndPrev; dtPrev2 = dtPrev; bpPrev = bpCur; ndPrev = ndCur; dtPrev = dt; {vsCur, LsCur, bpCur, ndCur, logLeftCur} = r[[2 ;; 6]]; tCur = tCur + dt; nSteps++;
       maxVerts = Max[maxVerts, Length[vsCur]]; maxObs = Max[maxObs, r[[7]]]; totPush += r[[8]]; totNewton += r[[9]]; dtNextCur = r[[10]]; zstCur = r[[11]];
       If[Mod[nSteps, 100] == 0, Print["    [progress] step ", nSteps, ", t = ", N[tCur, 6], ", dt = ", sf[dt], ", next dt ", sf[dtNextCur], ", vertices ", Length[vsCur], ", retries ", nRetry, ", zero statuses ", zstCur,
          "; the step is limited by ", r[[12]][[1]], " at ", r[[12]][[2]], " (distance ", sf[r[[12]][[3]]], ", speed ", sf[r[[12]][[4]]], "; nearest other obstacle at ", sf[r[[12]][[5, 1]]], "; ", r[[12]][[6]], " obstacles)", tm[]]]; Break[],
       tries++; nRetry++; dt = dt/2; failTally[r[[2]]] = Lookup[failTally, r[[2]], 0] + 1; If[Length[r] >= 3, zstCur = r[[3]]];
       If[tries > 10, failure = r[[2]] <> " at t = " <> ToString[N[tCur + 2 dt]]; Break[]]]]]];
   If[failure === None,
    Module[{cv = curveAt[tCur], dense, LsAlong, res, resB, res2, consist, rightOK, bumps, zsC, offK, dMin, pp, TS = AbsoluteTime[]},
     setNodeInfo[ndCur, Join[bpCur, polesAll]];
     zsC = Join @@ Table[zeroU[tCur] + 2 Pi I n, {n, -1, 1}]; offK = Keys[Select[zstCur, # === "off" &]];
     quadSingN = Module[{dz = polyDists[N[zsC], N[vsCur]]}, N[Join[bpCur, zsC[[Select[Range[Length[zsC]], ! (MemberQ[offK, #] && dz[[#]] < delta/4) &]]], polesAll, ndCur]]];   (* all zeros except the transparent ones lying on the contour (off the sheet of every nearby part of the contour: the panel rule would otherwise get a zero distance), and the nodes (not singular for the integrand, but the ROOT SELECTION needs Gauss nodes much closer than the node disc) *)
     dense = trackAlongDense[cv, vsCur, N[Join[bpCur, zsC, polesAll, ndCur]]]; LsAlong = dense[[1]];
     consist = Max[MapThread[Abs[#1 - #2]/Max[Abs[#1], 10^-300] &, {LsAlong, LsCur}]];
     pp = periodPoly[cv, vsCur, logLeftCur]; res = {pp[[1]] + tails[Re[Last[vsCur]], logLeftCur, pp[[2]]], pp[[2]], pp[[3]], pp[[4]]};
     resB = periodPolyB[cv, vsCur, LsAlong, logLeftCur, pp[[5]]];
     res2 = Block[{panelScale = 1/2}, periodFull[cv, vsCur, logLeftCur]];
     rightOK = Abs[res[[3]]/(cv["cR"] muOf[Last[vsCur]]^kS) - 1];
     bumps = Max[Abs[Im[N[vsCur]]]];
     dMin = <|"nodes" -> Min[polyDists[N[ndCur], N[vsCur]]], "bp" -> Min[polyDists[N[bpCur], N[vsCur]]], "poles" -> Min[polyDists[N[polesAll], N[vsCur]]],
        "zeros on" -> Min[Append[polyDists[N[zsC[[Complement[Range[Length[zsC]], offK]]]], N[vsCur]], Infinity]], "zeros off" -> If[offK === {}, Infinity, Min[polyDists[N[zsC[[offK]]], N[vsCur]]]]|>;
     worstTrack = Max[worstTrack, Abs[(resB[[1]] + tails[Re[Last[vsCur]], logLeftCur, resB[[2]]])/res[[1]] - 1]]; worstQuad = Max[worstQuad, Abs[res2[[1]]/res[[1]] - 1]];
     If[rightOK > 10^-6, Module[{fromL, fromR, L, bad},
       fromL = ConstantArray[0, Length[vsCur]]; L = leftRoot[cv, First[vsCur]]; fromL[[1]] = L; Do[L = retrack[cv, vsCur[[j - 1]], vsCur[[j]], L, delta/8]; fromL[[j]] = L, {j, 2, Length[vsCur]}];
       fromR = ConstantArray[0, Length[vsCur]]; L = rightRoot[cv, Last[vsCur]]; fromR[[-1]] = L; Do[L = retrack[cv, vsCur[[j + 1]], vsCur[[j]], L, delta/8]; fromR[[j]] = L, {j, Length[vsCur] - 1, 1, -1}];
       bad = Flatten[Position[MapThread[Abs[#1 - #2] > 10^-12 Abs[#1] &, {fromL, fromR}], True]];
       Print["    RIGHT-END FAILURE: tracking from the left and from the right disagree at ", Length[bad], " of ", Length[vsCur], " vertices, indices ", If[bad === {}, {}, {First[bad], Last[bad]}]]]];
     Print["  t = ", N[tCur, 5], ": period = ", N[res[[1]], 18], "  |.| e^{-Re h <omega_c,d> t} = ", sf[Abs[res[[1]]] Exp[-Re[hV] vC tCur]], ";  vertices ", Length[vsCur], ", max |Im u| ", sf[bumps], ", U = ", N[Uof[tCur]],
       ";  right end/(cR mu^k) - 1: ", sf[rightOK], ";  independent tracking: ", resB[[3]], " of ", res[[4]], " Gauss nodes differ", If[resB[[3]] > 0, " (first at " <> ToString[resB[[4]]] <> ")", ""], ", period ratio - 1: ", sf[Abs[(resB[[1]] + tails[Re[Last[vsCur]], logLeftCur, resB[[2]]])/res[[1]] - 1]],
       ";  halved panels: ratio - 1 = ", sf[Abs[res2[[1]]/res[[1]] - 1]], ";  along-polygon vs carried vertex roots ", sf[consist], ";  min distance of the contour to ", Normal[Round[dMin, 10^-6]],
       ";  steps ", nSteps, " (retries ", nRetry, ", Newton iterations ", totNewton, "), pushes ", totPush, ", max obstacles ", maxObs, ", zero statuses ", zstCur, ", tracking refinements ", trackHazards, "+", denseRefine,
       ";  |Re u|/t of the branch points <= ", sf[Max[Abs[Re[bpCur]]]/tCur], ";  next dt ", sf[dtNextCur], ";  sample time ", Round[AbsoluteTime[] - TS, 0.1], " s", tm[]];
     Print["    time per part (s): ", Round[timing, 0.1], ";  retries by reason: ", Merge[KeyValueMap[StringTake[#1, UpTo[60]] -> #2 &, failTally], Total]];
     AppendTo[samples, <|"t" -> tCur, "period" -> res[[1]], "periodB" -> resB[[1]] + tails[Re[Last[vsCur]], logLeftCur, resB[[2]]], "periodHalved" -> res2[[1]], "rightEnd" -> rightOK, "consist" -> consist, "nVert" -> Length[vsCur], "maxIm" -> bumps, "logLeft" -> logLeftCur, "logRight" -> res[[2]], "nodes" -> res[[4]], "bp" -> bpCur, "nodesU" -> ndCur, "statuses" -> zstCur, "minDist" -> dMin, "polygon" -> vsCur|>]; saveCkpt[]]]], {ts, sampleTimes}];
If[failure =!= None, Print["FAIL  the continuation stopped: ", failure]; nFail++];
Print["  continuation done: ", nSteps, " steps, ", nRetry, " retries, max vertices ", maxVerts, ", pushes ", totPush, tm[]];
chk["the continuation reached T = " <> ToString[N[Tmax]] <> " without a failure", failure === None && tCur >= Tmax - 10^-12];
chk["at every sample the tracked root ends on the mu^k root (the contour stays in the class of the ray)", samples =!= {} && Max[#["rightEnd"] & /@ samples] < 10^-6];
chk["at every sample the independent sheet assignment along the polygon (restarted on every segment from the dense tracking) gives the same period to 1e-20", samples =!= {} && worstTrack < 10^-20];
chk["at every sample the quadrature is converged: the adaptive panels and the halved panels agree to 1e-20", samples =!= {} && worstQuad < 10^-20];
Put[{"type" -> TT, "ray" -> {kS, mRay}, "rayIndex" -> rayArg, "k" -> mRay, "dd" -> dd, "T" -> Tmax, "h" -> hV, "delta" -> delta, "t0" -> t0, "vC" -> vC, "hp" -> hp, "detourSide" -> detourSide, "samples" -> samples, "finalPolygon" -> vsCur, "finalBranchPoints" -> bpCur, "finalNodes" -> ndCur, "failure" -> failure,
   "note" -> "continuation of the ray period Pi_k along X = xi + t d (d with Dynkin labels dd, t real): samples = associations t, period (also with the independent sheet assignment and with halved panels), right-end check, along-polygon vs carried vertex roots, vertices, max |Im u|, the continued logs of (-1)^k Lambda at the ends, quadrature nodes, the simple branch points and the nodes (u-plane of the ray), the zero statuses (on/off the contour's sheet), the minimal distances of the contour to the singular points, the polygon"},
  If[TT == 6, dataDir <> "/e6lg-lr-k" <> ToString[mRay] <> tag <> ".m", dataDir <> "/e7lg-lr-r" <> ToString[rayArg] <> tag <> ".m"]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
