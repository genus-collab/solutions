(* e8op-unique.wls -- E8 Iritani form, Stage 0 (agent op): the family line through xi is unique.
   (a) STRUCTURAL: xi is off the walls (1 <= m_beta <= 119), so u is a local biholomorphism at xi (det L_W = 1) and F_xi = u^-1(u(xi) - C e_3)
       is a smooth curve at xi with the tangent (du/dx)^-1 e_3; the exact check that this tangent is parallel to v.  With v primitive, every
       root-lattice direction of a family line through xi is k v, of norm 30 k^2: within norm <= 30 only +-v.
   (b) ENUMERATION (the E7 analogue, op7 S1, norm <= 12): all 3721680 = 240 sum_{n<=15} sigma_3(n) root-lattice vectors of norm <= 30, in the
       standard coordinates of E8 (Bourbaki), with the NECESSARY filter "p_n(248) is constant along xi + s v for n = 1..4" (T_1..T_4 have no
       u_3: omega_3 is not <= 4 theta in the dominance order), applied as two random real projections (a true family line gives exactly 0),
       and the survivors tested EXACTLY (all eight characters along the line).  Expected survivors: v and -v.
   CONTROLS: the filter rejects v + alpha_1 and a random vector; the Gram matrix of the standard simple roots is the project Cartan matrix. *)
scriptDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
Get[scriptDir <> "/e8op-lib.wl"];
Print["e8op-unique.wls   ", DateString[]];
loadWeights[];
dat = Get[scriptDir <> "/data/e8op-line.m"]; vR = dat["v"]; vx = dat["vx"]; u0 = dat["u0"];
(* ---------------- (a) the tangent of F_xi at xi ---------------- *)
chk["xi is off the walls: 1 <= m_beta <= 119 for every positive root (so u is a local biholomorphism at xi: det L_W = 1)", Min[mB /@ pos] >= 1 && Max[mB /@ pos] <= 119 && Det[LWmat] == 1];
LxInv = invMatZ[LxZ]; tvec = redZ /@ LxInv[[All, 3]];
kap = redZ[-tvec[[1]]];   (* vR[[1]] = -1 *)
chk["(a) the tangent (du/dx)^-1 e_3 of F_xi at xi equals kappa v EXACTLY (kappa in Q(zeta120)): the line is THE branch of F_xi through xi",
  AllTrue[Range[8], redZ[tvec[[#]] - kap vR[[#]]] === 0 &], "kappa = " <> ToString[InputForm[kap]] <> " = " <> ToString[numZ[kap]]];
chk["(a) v is primitive (gcd of its root coordinates 1), so the root-lattice vectors parallel to v are k v, of norm 30 k^2: within norm <= 30 only +-v", GCD @@ vR == 1];
(* ---------------- (b) the enumeration ---------------- *)
A2 = 2 {{1/2, -1/2, -1/2, -1/2, -1/2, -1/2, -1/2, 1/2}, {-1, 1, 0, 0, 0, 0, 0, 0}, {0, -1, 1, 0, 0, 0, 0, 0}, {0, 0, -1, 1, 0, 0, 0, 0}, {0, 0, 0, -1, 1, 0, 0, 0}, {0, 0, 0, 0, -1, 1, 0, 0}, {0, 0, 0, 0, 0, -1, 1, 0}, {1, 1, 0, 0, 0, 0, 0, 0}};
chk["the simple roots in the standard coordinates (Bourbaki alpha_1, alpha_3, alpha_4, alpha_5, alpha_6, alpha_7, alpha_8, alpha_2 = the project order) have the project Cartan matrix", (A2 . Transpose[A2])/4 === cart];
fw3 = cinv[[3]]; theta = cinv[[7]];
chk["omega_3 (the trivalent node) is not <= 4 theta but is <= 5 theta in the dominance order: T_1..T_4 are free of u_3, T_5 is not (the filter p_n(248) constant, n <= 4, is a necessary condition for a family line)",
  ! AllTrue[4 theta - fw3, # >= 0 &] && AllTrue[5 theta - fw3, # >= 0 &]];
t4 = Select[Tuples[Range[-5, 5], 4], # . # <= 30 &]; t4 = SortBy[t4, # . # &]; n4 = (# . #) & /@ t4;
intVecs = Join @@ Table[Module[{nb = LengthWhile[n4, # <= 30 - n4[[i]] &]}, Join[ConstantArray[t4[[i]], nb], t4[[1 ;; nb]], 2]], {i, Length[t4]}];
intVecs = Pick[intVecs, Mod[Total[intVecs, {2}], 2], 0];
t4o = Select[Tuples[{-9, -7, -5, -3, -1, 1, 3, 5, 7, 9}, 4], # . # <= 120 &]; t4o = SortBy[t4o, # . # &]; n4o = (# . #) & /@ t4o;
halfVecs = Join @@ Table[Module[{nb = LengthWhile[n4o, # <= 120 - n4o[[i]] &]}, Join[ConstantArray[t4o[[i]], nb], t4o[[1 ;; nb]], 2]], {i, Length[t4o]}];
halfVecs = Pick[halfVecs, Mod[Total[halfVecs, {2}], 4], 0];
D2 = Developer`ToPackedArray[Join[2 intVecs, halfVecs]]; Clear[intVecs, halfVecs];
D2 = Pick[D2, Unitize[Total[D2^2, {2}]], 1];     (* drop the zero vector *)
nTot = Length[D2]; thetaSum = 240 Sum[DivisorSigma[3, n], {n, 15}];
Print["  enumerated ", nTot, " lattice vectors of norm <= 30 (", thetaSum, " expected from the theta series)", tm[]];
chk["(b) the enumeration is complete: " <> ToString[nTot] <> " root-lattice vectors of norm <= 30 = 240 sum_{n=1}^{15} sigma_3(n) = " <> ToString[thetaSum] <> " (distinct by construction: distinct pairs of 4-tuples, the integer and half-integer families disjoint)", nTot == thetaSum];
chk["(b) all enumerated vectors have norm <= 30 and 2 v in (2Z)^8 or (2Z+1)^8 with sum 4 | sum(2 v) (the E8 lattice as D8^+)", Max[Total[D2^2, {2}]] <= 120 && Min[Total[D2^2, {2}]] >= 8];
(* x-coordinates <alpha_l, v> = (A2 . 2v)/4 *)
VXall = (D2 . Transpose[A2]); chk["(b) <alpha_l, v> is an integer for every enumerated vector", Max[Mod[VXall, 4]] == 0]; VXall = Developer`ToPackedArray[Quotient[VXall, 4]];
chk["(b) v and -v are among the enumerated vectors (x-coordinates " <> ToString[vx] <> ")", MemberQ[VXall, vx] && MemberQ[VXall, -vx]];
Print["  x-coordinates computed", tm[]];
(* the filter: for every e != 0 and n = 1..4, sum_{beta : <beta,v> = e} zeta^(-n m_beta) = 0; two random real projections phi of Q(zeta120) and random weights *)
mbAll = mB /@ roots; rootsRC = Developer`ToPackedArray[roots];
SeedRandom[20261009];
phiTab[f_] := Table[Module[{cl = CoefficientList[redZ[zz^k], zz]}, PadRight[cl, 32] . f], {k, 0, NC - 1}];
mkW[] := Module[{f = RandomReal[{-1, 1}, 32], rho = RandomReal[{1/2, 2}, 4], ph}, ph = phiTab[f]; N[Table[Sum[rho[[n]] ph[[Mod[-n mbAll[[r]], NC] + 1]], {n, 4}], {r, 240}]]];
w1 = mkW[]; w2 = mkW[]; rE1 = RandomReal[{1/2, 2}, 15]; rE2 = RandomReal[{1/2, 2}, 15]; rE1[[8]] = 0; rE2[[8]] = 0;   (* index e + 8; e = 0 excluded *)
testVals[VX_] := Module[{P = N[VX] . N[Transpose[rootsRC]], acc1, acc2, ind},
   acc1 = ConstantArray[0., Length[VX]]; acc2 = acc1;
   Do[If[e != 0, ind = 1 - Unitize[P - e]; acc1 += rE1[[e + 8]] (ind . w1); acc2 += rE2[[e + 8]] (ind . w2)], {e, -7, 7}];
   {acc1, acc2}];
chunk = 40000; nCh = Ceiling[nTot/chunk]; surv = {};
Do[Module[{lo = (c - 1) chunk + 1, hi = Min[c chunk, nTot], tv, hits},
   tv = testVals[VXall[[lo ;; hi]]];
   hits = Pick[Range[lo, hi], UnitStep[10^-7 - Abs[tv[[1]]]] UnitStep[10^-7 - Abs[tv[[2]]]], 1];
   surv = Join[surv, hits];
   If[Mod[c, 20] == 0, Print["    chunk ", c, " of ", nCh, ", survivors so far ", Length[surv], tm[]]]], {c, nCh}];
Print["  filter done: ", Length[surv], " survivors of ", nTot, tm[]];
survVX = VXall[[surv]];
chk["(b) the filter keeps v and -v (it is a necessary condition, evaluated to 1e-7)", MemberQ[survVX, vx] && MemberQ[survVX, -vx]];
Print["  survivors (x-coordinates): ", survVX];
(* exact test of the survivors *)
exactLine[vxx_] := Module[{S = sumsAt[qxi, vxx], u}, u = charsFromSums[S]; {AllTrue[{1, 2, 4, 5, 6, 7, 8}, redL[u[[#]] - u0[[#]]] === 0 &], redL[u[[3]] - u0[[3]]] =!= 0}];
exRes = Table[{s, exactLine[s]}, {s, survVX}];
famLines = Select[exRes, #[[2, 1]] &][[All, 1]];
Print["  exact survivors (family lines): ", famLines, tm[]];
chk["(b) UNIQUENESS: exactly two root-lattice vectors of norm <= 30, v and -v, keep u_i(xi + s v) = u_i(xi) for i != 3 as exact Laurent identities (u_3 is not constant on them)",
  Sort[famLines] === Sort[{vx, -vx}] && AllTrue[Select[exRes, #[[2, 1]] &], #[[2, 2]] &]];
ctrl["the filter value at v + alpha_1 is far from zero (the filter is not vacuous)", Module[{tv = testVals[{vx + cart[[1]]}]}, Abs[tv[[1, 1]]] > 10^-3]];
ctrl["the filter value at a random enumerated vector is far from zero", Module[{tv = testVals[{VXall[[RandomInteger[{1, nTot}]]]}]}, Abs[tv[[1, 1]]] > 10^-3 || Abs[tv[[2, 1]]] > 10^-3]];
ctrl["the filter value at v itself vanishes to 1e-12 (the threshold has margin)", Module[{tv = testVals[{vx}]}, Abs[tv[[1, 1]]] < 10^-12 && Abs[tv[[2, 1]]] < 10^-12]];
Put[<|"note" -> "e8op-unique.wls: the tangent of F_xi at xi and the uniqueness of the family line among root-lattice vectors of norm <= 30",
   "kappa" -> kap, "nEnumerated" -> nTot, "filterSurvivors" -> survVX, "familyLines" -> famLines, "checks" -> {nPass, nFail}|>, scriptDir <> "/data/e8op-unique.m"];
finish[];
