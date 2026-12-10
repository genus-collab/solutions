(* k8-setup.wl -- S0 (inputs: binding by sha256, consistency) and S1 (the matrices rebuilt with inert Gamma, H and e^{i pi x}, compared
   with the stored data) for the m6-K scripts (E8).  Read with Get after k8-lib.wl.  ASCII only. *)

(* ============================== S0  inputs ============================== *)
section["S0  inputs (read only; every file bound by its full sha256 and checked here) and their consistency"];
inList = {
   {"group", PROJ <> "/scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"},
   {"rays", PROJ <> "/work/eki/data/e8lg-rays.m", "d7732b22b7a4d00181f129343b93798c59274ef15c965c15c4d3ecc7520238e8"},
   {"frame", PROJ <> "/work/eki/data/e8lg-frame.m", "70b9019197ea7c2ef2a6e9350ed7f3d9381c7cefeabcdbc322e1d6e120388928"},
   {"fix", PROJ <> "/work/eki/data/e8lg-fix.m", "e7a607f613e6d80d3f9bde170ac273e8daec4d2b699a2e4eb4629f6826bd6306"},
   {"k2", PROJ <> "/work/eki/data/e8lg-k2.m", "75efd75d0c87c94edefad320f3075e7e16192d63ad1601a652b5b133e57e801f"},
   {"MKexact", PROJ <> "/cluster/e8-pilots/e8-k1x/work/route2e8/k1x/data/e8k1x-result.m", "00f05639ee24fe523d21d14a54be79ce2fe1de81d8705d4b246da98410300100"},
   {"MKlog", PROJ <> "/cluster/e8-pilots/e8-k1x/logs/analyse.log", "8a5cfbbc73edb35e953c5f35b98a70a20fd0dc3fd9213e1a1150cef920db01a6"},
   {"MKcand", PROJ <> "/work/eki/data/e8lg-mkformula.m", "addf19b77d4ea54a73c0559127bdc01f3156d56e9e40e6c938f4389e8e47e5b7"},
   {"orbits", PROJ <> "/scripts/data/e8/e8-orbits.m", "f4eb6bb437bf7f28cd70171114f41edec105ac816b8ce8806771614e9588a285"},
   {"logFrame", PROJ <> "/work/eki/logs/e8lg-frame.log", "9e5bb429c08b24d35f153932192f9f8a4b7a32799c3914ab3d00b4fc6ab0bb97"},
   {"logK2", PROJ <> "/work/eki/logs/e8lg-k2.log", "f93318230fa48bcce01bc5e8c98b382e5281ea253a8b830eed22ae7dba9f2dde"},
   {"logMKformula", PROJ <> "/work/eki/logs/e8lg-mkformula.log", "f6c3afd7ac2d5b96887148f68ff447b4cc579cc76553c76454b8ed12339e696b"},
   {"logRaysClosed", PROJ <> "/work/eki/logs/e8lg-rays3-closed.log", "3304cf43c4e27bed1173de792cfccf08f7377505f7d1b3f086ef6fe18770cd17"}};
inB = bindInputs[inList];
inF = Association[Table[e[[1]] -> e[[2]], {e, inList}]];
gd = Global`pkgGet[inF["group"]];
{classNames, irrNames, clSize, centOrd, invClass, dims, chi, ages, ordersG, nodeChar, Cart, marks, cycG, galCl, galIrr, posRoots} =
  {"classNames", "irrNames", "clSize", "centOrd", "invClass", "dims", "chi", "ages", "orders", "nodeChar", "Cart", "marks", "cyclotomic",
    "galoisClass", "galoisIrrep", "posRoots"} /. gd;
rd = Global`pkgGet[inF["rays"]];
{chosen, iotaB, Bclosed, nuB, zB} = {"chosen", "iotaB", "Bclosed", "nu", "z"} /. rd;
fr = Global`pkgGet[inF["frame"]];
{GammaXd, chXd, chXw, etaXd, GammaZd, chZd, etaZd, chiZd, chiXd, kAt, kC, wts, ptNames, frCl, frIrr, frNw} =
  {"GammaX", "chX", "chXw", "etaX", "GammaZ", "chZ", "etaZ", "chiZ", "chiX", "kAt", "kC", "wts", "ptNames", "classNames", "irrNames", "Nw"} /. fr;
fx = Global`pkgGet[inF["fix"]];
{ptsF, lamP, lamC, cN, psiAt, psiC, phiAt, phiC, CinvF, etaZfix, armsF} =
  {"pts", "lamP", "lamC", "cN", "psiAt", "psiC", "phiAt", "phiC", "Cinv", "etaZ", "arms"} /. fx;
k2 = Global`pkgGet[inF["k2"]];
{raysK2, LP, LW, LR, AinvClosed, ptNamesK2, wtsK2} = {"rays", "LP", "LW", "LR", "AinvClosed", "ptNames", "wts"} /. k2;
mkx = Global`pkgGet[inF["MKexact"]];
{MK, detMKx, testX, Vx, isoIdx, tangX} = {"MK", "detMK", "test", "V", "isoIdx", "tangent"} /. mkx;
mkLog = Global`pkgImport[inF["MKlog"], "Lines"];
mkc = Global`pkgGet[inF["MKcand"]]; MKc = "MK" /. mkc; degsC = "degs" /. mkc;
orbD = Global`pkgGet[inF["orbits"]]; roots240 = "roots" /. orbD;
np = Length[wts]; ncl = Length[irrNames]; nsec = ncl - 1; nr = Length[chosen]; fs = ages[[2 ;; ncl, 1]];
zero99 = ConstantArray[0, {ncl, ncl}];
Print["  classes ", classNames, ";  irreducibles ", irrNames, ";  rays m on C_30 ", chosen];
Print["  isolated fixed points ", ptNames, " with tangent weights/nu ", wts, ";  C = E_", cN];
chk["group data of 2I: |G| = 120 = sum of dim^2 = sum of the class sizes, 9 classes, |C(g)| = 120/|class|, cyclotomic polynomial Phi_120",
  Total[dims^2] == 120 && Total[clSize] == 120 && ncl == 9 && centOrd == 120/clSize && Expand[cycG - cycW] === 0 && frNw == 120];
chk["ages: f1(c) + f2(c) = 1 and 0 < f1(c) <= 1/2 on the eight twisted sectors (every twisted sector has age 1, so rmk:E6Ihomog applies)",
  ages[[1]] === {0, 0} && andAll[Table[ages[[c, 1]] + ages[[c, 2]] == 1 && 0 < ages[[c, 1]] <= 1/2, {c, 2, ncl}]]];
chk["every class of 2I is self-inverse (invClass = identity), so eta_X is diagonal", invClass === Range[ncl]];
pos2 = First[First[Position[irrNames, "2"]]];
chk["V = 2 is the natural representation: chi_2(g_c) = 2 cos(2 pi f1(c)) = zeta_120^(120 f1) + zeta_120^(-120 f1) exactly in all nine classes",
  andAll[Table[zeroW[chi[[pos2, c]] - (w^Mod[120 ages[[c, 1]], 120] + w^Mod[-120 ages[[c, 1]], 120])], {c, ncl}]]];
chk["the frame data use the class and irreducible orders of the group data", frCl === classNames && frIrr === irrNames];
chk["Part B data: nine rays, all on the component C_30, in the row order of the closed corner form e8lg-k2.m; nu = 1 in Bclosed",
  nr == 9 && raysK2 === Table[{30, m}, {m, chosen}] && nuB == 1 && Length[iotaB] == nsec];
chk["Part B insertions on C_30: integer coefficients, a_{c,n} = a_{c,-n}, iota_[-1] = 1, and |n| = 30 (1 - 2 f1(c)) for every monomial (so each entry of B is ONE Gamma product)",
  iotaB[[1]] === {{0, 1}} && andAll[Table[Module[{lst = iotaB[[c]]},
      And @@ (IntegerQ /@ lst[[All, 2]]) && Sort[lst] === Sort[({-#[[1]], #[[2]]} &) /@ lst] && And @@ Table[Abs[t[[1]]] == 30 (1 - 2 fs[[c]]), {t, lst}]], {c, nsec}]]];
ekiLogs = Table[Select[StringTrim /@ Global`pkgImport[inF[k], "Lines"], # =!= "" &], {k, {"logFrame", "logK2", "logMKformula", "logRaysClosed"}}];
chk["provenance of the EKI data (24 Sep 2026): the logs of eklg-frame.wls (8), eklg-k2.wls (8), eklg-mkformula.wls (8) and e8lg-rays.wls (closed), bound above, end with ALL CHECKS PASSED, have no FAIL line, and are runs for type E8",
  AllTrue[ekiLogs, Last[#] === "ALL CHECKS PASSED" && Select[#, StringStartsQ[#, "FAIL"] &] === {} &] &&
   StringContainsQ[ekiLogs[[1, 2]], "type E8"] && StringContainsQ[ekiLogs[[2, 2]], "type E8"] && StringContainsQ[ekiLogs[[3, 2]], "type E8"] && AnyTrue[ekiLogs[[1]], StringContainsQ[#, "e8lg-fix.m and e8lg-frame.m"] &] &&
   AnyTrue[ekiLogs[[4]], StringContainsQ[#, "closed"] &]];
mkLogTrim = Select[StringTrim /@ mkLog, # =!= "" &];
chk["the K1X log analyse.log (bound above) ends with ALL CHECKS PASSED, has no FAIL line, reports 36 checks and 10 of 10 controls, and records that e8k1x-result.m was written",
  Last[mkLogTrim] === "ALL CHECKS PASSED" && Select[mkLogTrim, StringStartsQ[#, "FAIL"] &] === {} &&
   AnyTrue[mkLogTrim, StringContainsQ[#, "checks: 36 passed, 0 failed;  controls: 10 of 10 detected"] &] &&
   AnyTrue[mkLogTrim, StringStartsQ[#, "written"] && StringContainsQ[#, "e8k1x-result.m"] &]];
chk["the K1X result (decision D-12, bound by sha256 above) is a full run (test -> False) with det M_K = q^164, and its M_K equals the candidate e8lg-mkformula.m in all 81 entries",
  testX === False && Together[detMKx - q^164] === 0 && Dimensions[MK] == {9, 9} && Map[Together, MK - MKc, {2}] === zero99];
chk["fixed-point data: kAt = -lambda_p (column O_Z: 0), kC = (-lambda_C, delta_{k,3}), C = E_3, weights (-2j, 2j+2), names as in e8lg-k2.m",
  kAt[[All, 1 ;; 8]] === -lamP && kAt[[All, 9]] === ConstantArray[0, np] && kC[[1 ;; 8, 1]] === -lamC && kC[[1 ;; 8, 2]] === UnitVector[8, 3] &&
   kC[[9]] === {0, 0} && cN == 3 && wts === ptsF[[All, 3]] && ptNames === ptsF[[All, 1]] && ptNames === ptNamesK2 && wts === wtsK2 &&
   And @@ ((Total[#] == 2 && EvenQ[#[[1]]] && #[[1]] < 0) & /@ wts) && np == 7];
chk["the tangent weights of the K1X clusters are those of e8lg-fix.m at the seven points", tangX === wts && isoIdx === Range[np]];
jj = -wts[[All, 1]]/2;
Print["  j with (a1, a2) = (-2j, 2j+2): ", jj];

(* ============================== S1  the matrices ============================== *)
section["S1  the matrices with inert Gamma, H and e^{i pi x} (h = hh, nu = z hh/2), and their EXACT agreement with the stored data"];
toInert[e_] := (e /. {Gamma[x_] :> gam[Expand[x]], HarmonicNumber[x_] :> harm[Expand[x]]}) /. Power[E, x_] :> ep[Expand[x/(I Pi)]];
normI[e_] := e /. {gam[x_] :> gam[Expand[x]], harm[x_] :> harm[Expand[x]], ep[x_] :> If[Expand[x] === 0, 1, ep[Expand[x]]]};   (* ep[0] = 1 *)
sameQ[a_, b_] := Together[normI[a] - normI[b]] === 0;
sameM[a_, b_] := Dimensions[a] == Dimensions[b] && andAll[MapThread[sameQ, {a, b}, 2]];
qE = ep[hh];                                                                (* q = e^{i pi h} *)
Gc[c_] := If[c == 1, gam[-hh/2]^2/z, gam[fs[[c - 1]] - hh/2] gam[1 - fs[[c - 1]] - hh/2]];
(* B from the Part B recipe of e8lg-rays.m: row m = {e^{i pi h m} G(-h,0)/(30 z), h e^{i pi (h-1) m} sum_n a_{c,n} e^{i pi n m/30} G(1-h, n/30)/30},
   G(s, b) = Gamma((s+b)/2) Gamma((s-b)/2)/(2 Gamma(s)) (Gf of e8lg-rays.wls) *)
GfI[s_, b_] := gam[Expand[(s + b)/2]] gam[Expand[(s - b)/2]]/(2 gam[Expand[s]]);
Bsym = Table[Join[{ep[hh mm] GfI[-hh, 0]/(30 z)},
     Table[hh ep[(hh - 1) mm] Sum[t[[2]] ep[t[[1]] mm/30] GfI[1 - hh, t[[1]]/30], {t, iotaB[[c]]}]/30, {c, nsec}]], {mm, chosen}];
GXsym = DiagonalMatrix[Join[{gam[1 + hh/2]^2}, Table[gam[ages[[c, 1]] + hh/2] gam[ages[[c, 2]] + hh/2]/z, {c, 2, ncl}]]];
GZsym = DiagonalMatrix[Join[Table[gam[1 + wts[[p, 1]] hh/2] gam[1 + wts[[p, 2]] hh/2], {p, np}], {gam[1 + hh], gam[1 + hh]}]];
GZsym[[np + 2, np + 1]] = -(2/z) harm[hh] gam[1 + hh];
chZsym = Table[Which[c <= np, ep[kAt[[c, j]] hh], c == np + 1, ep[kC[[j, 1]] hh], True, (2 Pi I/z) kC[[j, 2]] ep[kC[[j, 1]] hh]], {c, np + 2}, {j, ncl}];
AKsym = Table[Join[Table[(LP[[p, i]] /. q -> qE) gam[-wts[[p, 1]] hh/2] gam[-wts[[p, 2]] hh/2]/(z gam[-hh]), {p, np}],
     {(2 (LW[[i]] /. q -> qE) harm[-1 - hh] + Pi (LR[[i]] /. q -> qE))/z, LW[[i]] /. q -> qE}], {i, nr}];
Dsym = DiagonalMatrix[Join[ConstantArray[1, np + 1], {Pi/z}]];
Fsym = Pi^2/(z gam[-hh]);
etaZsym = DiagonalMatrix[Join[Table[1/(wts[[p, 1]] wts[[p, 2]] nu^2), {p, np}], {0, 0}]];
etaZsym[[np + 1, np + 1]] = 1/(2 nu^2); etaZsym[[np + 1, np + 2]] = 1/(2 nu); etaZsym[[np + 2, np + 1]] = 1/(2 nu);
etaXsym = DiagonalMatrix[Join[{1/(120 nu^2)}, Table[1/centOrd[[c]], {c, 2, ncl}]]];
chk["Gamma_X built from the ages equals GammaX of e8lg-frame.m (nu/z = h/2)", sameM[GXsym, toInert[GammaXd /. nu -> z hh/2]]];
chk["Gamma_Z built from the weights (with the entry -(2/z) H_h Gamma(1+h) in row omega_C, column 1_C) equals GammaZ of e8lg-frame.m", sameM[GZsym, toInert[GammaZd /. nu -> z hh/2]]];
chk["ch_Z built from kAt, kC equals chZ of e8lg-frame.m", sameM[chZsym, toInert[chZd /. nu -> z hh/2]]];
chk["ch_X: (ch_X)_{c,rho} = chi_rho(g_c^-1) = chi_rho(g_c) (group data) equals chXw and, exactly in Q(zeta_120), the stored exponential form chX",
  chXw === Transpose[chi][[invClass]] && andAll[Table[zeroW[(chXw[[c, r]] - (toInert[chXd[[c, r]]] /. ep[x_] :> epW[x]))], {c, ncl}, {r, ncl}]]];
chk["eta_Z and eta_X built from the weights and the centralisers equal etaZ, etaX of e8lg-frame.m (and etaZ of e8lg-fix.m)",
  Map[Together, etaZsym - etaZd, {2}] === zero99 && Map[Together, etaXsym - etaXd, {2}] === zero99 && Map[Together, etaZfix - etaZd, {2}] === zero99];
chk["A^{-1}_K built from LP, LW, LR equals AinvClosed of e8lg-k2.m (zz = z, q = e^{i pi h})", sameM[AKsym, toInert[AinvClosed /. {zz -> z, q -> qE}]]];
errB = Module[{bn = numAt[Bsym, 2 nuB/zB, 50]}, Max[Abs[Flatten[bn - Bclosed]]]/Max[Abs[Flatten[Bclosed]]]];
Print["  [NUM] |B(recipe) - Bclosed|/|Bclosed| at the stored (nu, z) = (1, ", zB, "): ", sf[errB]];
chk["[NUM, sanity] B built from the Part B recipe (chosen, iotaB) reproduces the stored tau-column matrix Bclosed at the stored (nu, z) to 1e-30 (threshold fixed in advance)", errB < 10^-30];

(* ---------- S1b  the hand-formula matrices (DEFINITIONS; their checks are in the scripts) ---------- *)
(* route Q: Q(zeta_60)(q), y = zeta_60;  route S: radicals sqrt5, i.  w^{[m]}_c := (-1)^m iota_c(e^{i pi m/30}), w_0 := 1 *)
qToV[e_] := (e /. q -> v^2) /. y -> w^2;
chiY = Map[wToY, chi, {2}]; chXy = Map[wToY, chXw, {2}];
chiVy = Table[If[c == 1, 2, y^Mod[60 ages[[c, 1]], 60] + y^Mod[-60 ages[[c, 1]], 60]], {c, ncl}];
wY = Table[Join[{1}, Table[(-1)^mm Sum[t[[2]] y^Mod[t[[1]] mm, 60], {t, iotaB[[c]]}], {c, nsec}]], {mm, chosen}];
OPq = Table[(-2 q^(chosen[[i]] + 1)/30) wY[[i, c]]/(q^2 - chiVy[[c]] q + 1), {i, nr}, {c, ncl}];
bb = wts/2;
LRq = Table[Join[Table[-4 LP[[p, i]]/((q^bb[[p, 1]] - q^-bb[[p, 1]]) (q^bb[[p, 2]] - q^-bb[[p, 2]])), {p, np}],
     {4 q (q^2 + 1) LW[[i]]/(q^2 - 1)^2 - 2 y^15 q iToY[LR[[i]]]/(q^2 - 1), -2 y^15 q LW[[i]]/(q^2 - 1)}], {i, nr}];
chZq = Table[Which[c <= np, q^kAt[[c, j]], c == np + 1, q^kC[[j, 1]], True, 2 y^15 kC[[j, 2]] q^kC[[j, 1]]], {c, np + 2}, {j, ncl}];
wS = Table[Join[{1}, Table[(-1)^mm Sum[t[[2]] Cos[Pi t[[1]] mm/30], {t, iotaB[[c]]}], {c, nsec}]], {mm, chosen}];
chiVS = Table[2 Cos[2 Pi ages[[c, 1]]], {c, ncl}];
OPS = Table[(-2 q^(chosen[[i]] + 1)/30) wS[[i, c]]/(q^2 - chiVS[[c]] q + 1), {i, nr}, {c, ncl}];
LRS = Table[Join[Table[-4 LP[[p, i]]/((q^bb[[p, 1]] - q^-bb[[p, 1]]) (q^bb[[p, 2]] - q^-bb[[p, 2]])), {p, np}],
     {4 q (q^2 + 1) LW[[i]]/(q^2 - 1)^2 - 2 I q LR[[i]]/(q^2 - 1), -2 I q LW[[i]]/(q^2 - 1)}], {i, nr}];
chZS = Table[Which[c <= np, q^kAt[[c, j]], c == np + 1, q^kC[[j, 1]], True, 2 I kC[[j, 2]] q^kC[[j, 1]]], {c, np + 2}, {j, ncl}];
chXS = Map[ToRadicals[RootReduce[# /. w -> Exp[2 Pi I/120]]] &, chXw, {2}];
swap22 = {1, 3, 2, 4, 5, 6, 7, 8, 9};
