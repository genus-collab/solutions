(* jet-lib.wl -- shared code of agent m6-jet (workflow lr8m6, E8 Iritani form, M6): the numerical confirmations of Prop. B (i), (ii).
   Loaded by the scripts of this folder with Get[BASE <> "jet-lib.wl"] (BASE = the folder of the calling script); bound by sha256 in every
   data file.  Contents:
   (A) bookkeeping: chk, ctrl, section; the input registry with the sha256 bindings (brief 1.8; the dictionary binaries recorded here);
   (B) the characters u(X) at X = xi + sum_l x_l alpha_l from the WEIGHTS: the Weyl orbits of the 24 dominant weights of u_3 (all the dominant
       weights of the eight fundamental representations; e8-orbits.m "dominant"), enumerated by lowering reflections (the code of
       LR8/p1 p1-mom.wls), and u_i(X) = cfpt_i + sum_orbits mult_i sum_{v in orbit} w^{p(v)} (e^{<v, x>} - 1), p(v) = -(v . marks) mod 120;
   (C) the curve P(mu, Lambda; u) = P_0(mu; u - Lambda e_3) from the user's T_l dictionary (DictFileRed.bin, SolFileE8Red.bin, read IN PLACE
       in the project root, never copied; the formulas of P/scripts/e8/e8lg-prep.wls and P/work/steinberg/nb/nb4-curve.wls):
       T_l(u) = sum_I n_{I,l} u^{M_I} (l = 1..120, T_0 = 1), P_0 = sum_j r_j (mu^j + mu^{240-j}) (r_120 once), r_j = sum_l (-1)^l C(j-l+7, 7) T_l;
       at a numerical u the monomials are rounded to Gaussian integers at 10^-Dfix and the dot products are EXACT integer dot products;
       error bounds from the rounding and from the precision of the monomials are computed and returned;
   (D) the nine rays of Part B on C_30, the singular points near each path at tau = 0, the panels of the quadrature, Gauss-Legendre rules;
   (E) the integrand, the Newton iteration, the root margins and the ray quadrature are in jet-quad.wl (loaded by jet.wls only).
   ASCII only. *)

(* ---------------------------------------- (A) bookkeeping ---------------------------------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sf[x_] := ToString[N[x, 3], InputForm];
sfm[x_] := If[NumericQ[x] && x != 0, ToString[ScientificForm[N[x], 3, NumberFormat -> (If[#3 === "", #1, Row[{#1, "e", #3}]] &)]], ToString[x]];
PJ = Global`pkgVProj;
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
inReg = <|
   "gd" -> {PJ <> "/scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"},
   "orb" -> {PJ <> "/scripts/data/e8/e8-orbits.m", "f4eb6bb437bf7f28cd70171114f41edec105ac816b8ce8806771614e9588a285"},
   "ins" -> {PJ <> "/scripts/data/e8/e8lg-ins.m", "6ca0ff86a14d46743efb125bb191b7b6478d14fd4fb00a03cb2c147f7db061a1"},
   "prep" -> {PJ <> "/scripts/data/e8/e8-prep.m", "9cad2e38d74930de6fb8f613c01bdd96abeac48d9570ea429d3a04ec4bb76429"},
   "curve" -> {PJ <> "/scripts/data/e8/curveE8-op.m", "e2a7413da3863472a890e6ae7506c9294edd2da6f81347989f6943fd57f94f93"},
   "rays" -> {PJ <> "/work/eki/data/e8lg-rays.m", "d7732b22b7a4d00181f129343b93798c59274ef15c965c15c4d3ecc7520238e8"},
   "sheet" -> {PJ <> "/cluster/e8-run1/e8-sheet/results/e8-sheet.m", "666a6ef0cc4619fc11eeae2f4c056a8d6b9fa7b13875546b50cf4bb9bc691fb4"},
   "xijets" -> {PJ <> "/work/route2e8/lr8/p1/data/e8-xijets.m", "939ae3acc37087cd9d617ed5b444a149a641a1b9d8cdb43df0963ce2d3b25cca"},
   "dict" -> {PJ <> "/DictFileRed.bin", "4e2fc11cbb2133bc439522a844a025479c68a5e353f638cd54ca5c26238c8f44"},
   "sol" -> {PJ <> "/SolFileE8Red.bin", "37757139ad5fa9b25b6f64bfb085650c917cd9aba54278c63315f09f6446dc64"}|>;
Do[inReg["num" <> ToString[i]] = {PJ <> "/work/eki/data/e8lg-rays-num" <> ToString[i] <> ".m",
    {"d7a3d429764bbf0972a0583dd680768a88826eecdb954ae070c480860eb3d838", "3017036ee19cc28a1833f3f140d2f47a6b20ddcf97f2c3048ebe8488a1520201",
      "056309a2c9ed37416a7cf40d64d0868e5709cb8e7ac223619de1c7245688e1c4", "dcc5e0a65d337a4d78800725eee75280c0c3c9809abb026a05977d1e2c1517a0",
      "8ed79ed816cfafbb8baab4bb9eb5631a11b18765523b2420521148edfedb9cc9", "b81a8a4d8d1c5aedc496db4982c2a5549b2d7f0c39d9080ee983c7b263fb2cd2",
      "fadf0370408845226f84f406e0f087f47216bc78a9151c82135126a6d39862cf", "7320f5803e0e4684cdfd28bfe11674c745fb2943c9e25a256652b44241e6af51",
      "5dd9c1cc9e275a999c83892cefe7fecf86872b969f497c49579cf74e80c93895"}[[i]]}, {i, 9}];
inHashes = <||>;
bindInputs[keys_List] := Module[{},
   Do[Module[{f = inReg[k][[1]], e = inReg[k][[2]], v}, v = sha[f]; inHashes[f] = v;
      chk["sha256 of " <> StringReplace[f, PJ -> "P"] <> " = " <> StringTake[e, 8] <> "... (bound)", v === e]], {k, keys}];
   If[Length[keys] >= 2,
    ctrl["the hash check separates files: " <> FileNameTake[inReg[keys[[2]]][[1]]] <> " does not match the binding of " <> FileNameTake[inReg[keys[[1]]][[1]]],
     inHashes[inReg[keys[[2]]][[1]]] =!= inReg[keys[[1]]][[2]]]];
   inHashes];
bindLocal[f_, label_] := Module[{v = sha[f]}, inHashes[f] = v; Print["  ", label, " ", f, "  sha256 ", v]; v];
staleClean[files_List] := Do[If[Global`pkgFileExistsQ[f], Global`pkgDeleteFile[f]; Print["  stale output deleted: ", f]], {f, files}];
spow[b_, 0] := 1; spow[b_, e_Integer?Positive] := b^e;
monom[v_, n_] := Times @@ MapThread[spow, {v, n}];

(* ---------------------------------------- E8 group data ---------------------------------------- *)
loadGroup[] := Module[{},
   gd = Global`pkgGet[inReg["gd"][[1]]];
   {Mm, Minv, Cart, posRoots, marks, cfpt, LW, LxG, classNames} = {"Mmat", "Minv", "Cart", "posRoots", "marks", "cfpt", "LW", "Lx", "classNames"} /. gd;
   mB = posRoots . marks; dynR = posRoots . Cart;
   wN[p_] := N[Exp[2 Pi I/120], p];];

(* ---------------------------------------- (B) the characters from the weights ---------------------------------------- *)
pw64 = 64^Range[0, 7];
orbitOf[lam_] := Module[{H = Total[lam], bk = <||>, res = {}, h, cur, d, codes, ord, mask, dk, sel, new, vals},
   bk[H] = {{lam}};
   For[h = H, h >= -H, h--,
    If[KeyExistsQ[bk, h],
     cur = Developer`ToPackedArray[Join @@ bk[h]]; bk = KeyDrop[bk, h];
     codes = cur . pw64; ord = Ordering[codes]; codes = codes[[ord]]; cur = cur[[ord]];
     mask = Join[{1}, 1 - UnitStep[-Abs[Differences[codes]]]];
     cur = Pick[cur, mask, 1];
     AppendTo[res, cur];
     d = cur . Cart;
     Do[dk = d[[All, k]];
       sel = Flatten[Position[UnitStep[-dk], 0]];
       If[sel =!= {},
        new = cur[[sel]]; new[[All, k]] = new[[All, k]] - dk[[sel]]; vals = dk[[sel]];
        Do[bk[h - v] = Append[Lookup[bk, h - v, {}], Pick[new, vals, v]], {v, Union[vals]}]], {k, 8}]]];
   Join @@ res];
buildOrbits[] := Module[{of = Global`pkgGet[inReg["orb"][[1]]], dom, uDims, t1 = AbsoluteTime[]},
   dom = "dominant" /. of; uDims = "uDims" /. gd;
   domAll = dom[[3]][[All, 1]];
   orbs = Table[Module[{o = orbitOf[lam], n, dy, ph},
      n = Length[o]; dy = Developer`ToPackedArray[o . Cart]; ph = Mod[-(o . marks), 120];
      <|"lam" -> lam, "size" -> n, "dyn" -> dy, "oh" -> SparseArray[Transpose[{ph + 1, Range[n]}] -> 1, {120, n}],
        "cnt" -> Normal[SparseArray[Transpose[{ph + 1, Range[n]}] -> 1, {120, n}] . ConstantArray[1, n]]|>], {lam, domAll}];
   multTab = Table[Table[{First[Flatten[Position[domAll, dd[[1]]]]], dd[[2]]}, {dd, dom[[i]]}], {i, 8}];
   Print["  ", Length[orbs], " Weyl orbits enumerated (", Total[#["size"] & /@ orbs], " weights)   [", Round[AbsoluteTime[] - t1, 0.1], " s]"];
   chk["every orbit has the size |W lambda| of e8-orbits.m (24 dominant weights of u_3, which contain those of all eight u_i)",
     (#["size"] & /@ orbs) === dom[[3]][[All, 3]] && AllTrue[Range[8], Function[i, SubsetQ[domAll, dom[[i]][[All, 1]]]]]];
   chk["sum over the dominant weights of mult |W lambda| = dim u_i for the eight fundamental representations",
     Table[Total[(#[[2]] & /@ multTab[[i]]) (orbs[[#[[1]]]]["size"] & /@ multTab[[i]])], {i, 8}] === uDims];
   chk["u(xi) = cfpt = (1, 3, 0, 3, -3, 3, -2, -2) EXACTLY from the phase counts of the orbits (w = e^{2 pi i/120}, reduced modulo Phi_120)",
     Table[PolynomialRemainder[Expand[Sum[t[[2]] (orbs[[t[[1]]]]["cnt"] . w^Range[0, 119]), {t, multTab[[i]]}]], Cyclotomic[120, w], w], {i, 8}] === cfpt];
   (* pilot-a run 1 used "u(xi) with the phases of -xi differs from cfpt" as a control: it is ILL-POSED (-1 is in W(E8), every weight multiset is
      symmetric, so the conjugate phases give the same real value) and was correctly not detected.  Replaced by the first-order check of p1-mom.wls:
      du_i/dx_a (xi) = sum_v mult w^p(v) <v, alpha_a> = Lx exactly, with its control (the phases of -xi change the odd moments). *)
   Module[{acc1 = Table[orbs[[j]]["oh"] . orbs[[j]]["dyn"], {j, Length[orbs]}], lin},
    lin[sgn_] := Table[PolynomialRemainder[Expand[Sum[t[[2]] (w^Mod[sgn Range[0, 119], 120] . acc1[[t[[1]], All, a]]), {t, multTab[[i]]}]], Cyclotomic[120, w], w], {i, 8}, {a, 8}];
    chk["du_i/dx_a at xi from the orbits = Lx of e8-group-data.m EXACTLY (the phase and Dynkin-label conventions of u(X))",
      lin[1] === Map[PolynomialRemainder[Expand[#], Cyclotomic[120, w], w] &, LxG, {2}]];
    ctrl["with the phases of -xi (w^-p) the linear parts differ from Lx (exact)",
      lin[-1] =!= Map[PolynomialRemainder[Expand[#], Cyclotomic[120, w], w] &, LxG, {2}]]];];
(* u(X), X = xi + sum_l x_l alpha_l, from the weights, at precision prec; returns {u, du} with du = u - cfpt *)
uAt[x_, prec_] := Module[{wp = N[Exp[2 Pi I Range[0, 119]/120], prec + 10], xs = SetPrecision[x, prec + 10], S, du},
   S = Table[Module[{o = orbs[[j]], s, ex}, s = o["dyn"] . xs; ex = Exp[s] - 1; wp . (o["oh"] . ex)], {j, Length[orbs]}];
   du = Table[Sum[t[[2]] S[[t[[1]]]], {t, multTab[[i]]}], {i, 8}];
   {cfpt + du, du}];

(* ---------------------------------------- (C) the curve from the T_l dictionary ---------------------------------------- *)
readDict[] := Module[{t1 = AbsoluteTime[]},
   Mx = Partition[Global`pkgBinaryReadList[inReg["dict"][[1]]], 8];
   nmat = Partition[Global`pkgBinaryReadList[inReg["sol"][[1]], "Integer64"], 120];
   NR = Length[Mx]; maxExp = Max[Mx]; M3 = Mx[[All, 3]];
   rowsE = Table[Flatten[Position[M3, s]], {s, 0, 9}];
   nAbsSum = Table[Total[Abs[nmat[[rowsE[[s + 1]]]]]], {s, 0, 9}];   (* exact integers, 10 x 120 *)
   Print["  dictionary read in place: ", NR, " rows, max exponent ", maxExp, ", packed: ", Developer`PackedArrayQ[nmat], "   [", Round[AbsoluteTime[] - t1, 0.1], " s]"];];
CHk = 100000;
rowDot[coef_, rows_] := Total[Table[With[{rr = rows[[i ;; Min[i + CHk - 1, Length[rows]]]]}, coef[[rr]] . nmat[[rr]]], {i, 1, Length[rows], CHk}]];
Bmat = Table[If[l <= j, (-1)^l Binomial[j - l + 7, 7], 0], {j, 0, 120}, {l, 0, 120}];
palin[rl_] := Join[rl, Reverse[Most[rl]]];
idxN3 = {1, 2, 4, 5, 6, 7, 8};
(* exact pass at an integer point with u_3 = 0 *)
dictExactAt[ucf_] := Module[{cpw, base, G},
   cpw = Table[If[k == 3, {}, ucf[[k]]^Range[0, maxExp]], {k, 8}];
   base = Times @@ Table[cpw[[k]][[Mx[[All, k]] + 1]], {k, idxN3}];
   G = Table[rowDot[base, rowsE[[s + 1]]], {s, 0, 9}];
   Table[(-1)^e palin[Bmat . Prepend[G[[e + 1]], If[e == 0, 1, 0]]], {e, 0, 9}]];
(* numerical pass: returns {lists (10 x 241, A_e = coefficient list of Lambda^e), absolute error bound per entry (10 x 241), diagnostics} *)
dictNumAt[uv_, dfix_] := Module[{pw, base, br, bi, G, u3 = uv[[3]], TE, lists, prc, baseErr, errS, errTE, errL, tA = AbsoluteTime[], tB, tC},
   pw = Table[If[k == 3, {}, uv[[k]]^Range[0, maxExp]], {k, 8}];
   base = Times @@ Table[pw[[k]][[Mx[[All, k]] + 1]], {k, idxN3}];
   prc = Min[Precision /@ base];
   br = Round[10^dfix Re[base]]; bi = Round[10^dfix Im[base]];
   tB = AbsoluteTime[];
   G = Table[(rowDot[br, rowsE[[s + 1]]] + I rowDot[bi, rowsE[[s + 1]]])/10^dfix, {s, 0, 9}];
   tC = AbsoluteTime[];
   baseErr = N[Abs[base] 10^-(Precision /@ base)];   (* machine reals *)
   errS = Table[N[nAbsSum[[s + 1]]] 10.^-dfix + baseErr[[rowsE[[s + 1]]]] . Abs[nmat[[rowsE[[s + 1]]]]], {s, 0, 9}];
   TE = Table[Sum[Binomial[s, e] If[s == e, 1, u3^(s - e)] G[[s + 1]], {s, e, 9}], {e, 0, 9}];
   errTE = Table[Sum[Binomial[s, e] If[s == e, 1., N[Abs[u3]]^(s - e)] errS[[s + 1]], {s, e, 9}], {e, 0, 9}];
   lists = Table[(-1)^e palin[Bmat . Prepend[TE[[e + 1]], If[e == 0, 1, 0]]], {e, 0, 9}];
   errL = Table[palin[Abs[N[Bmat]] . Prepend[errTE[[e + 1]], 0.]], {e, 0, 9}];
   {lists, errL, <|"basePrecision" -> prc, "secMonomials" -> Round[tB - tA, 0.1], "secDots" -> Round[tC - tB, 0.1], "secTotal" -> Round[AbsoluteTime[] - tA, 0.1]|>}];
(* the curve at the orbifold point: A_e = (-1)^e Pe[[e+1]] (the notebook lambda = -Lambda) *)
loadCurve0[] := Module[{cv = Global`pkgGet[inReg["curve"][[1]]], Pe},
   Pe = "Pe" /. cv;
   A0lists = Table[(-1)^e PadRight[CoefficientList[Pe[[e + 1]], mu], 241], {e, 0, 9}];
   A9exact = A0lists[[10]];];

(* ---------------------------------------- (D) rays, singular points, panels ---------------------------------------- *)
rayList = {0, 8, 10, 17, 18, 26, 35, 49, 51};
loadRays[] := Module[{},
   rd = Global`pkgGet[inReg["rays"][[1]]];
   {chosenB, specialB, iotaB, cleanB} = {"chosen", "special", "iotaB", "clean"} /. rd;
   isSpecial = Association[Table[m -> specialB[[m + 1]], {m, 0, 59}]];
   rDet = 1/25;];
(* the singular points at tau = 0 near the path of the ray m (u-plane, u = log(mu/mustar), mustar = e^{i pi m/30}): the crossings of C_30 with the other components
   (Lambda_30 = s_j (mu^j + mu^-j), j = 5, 6, 10, 15, s = -1, 1, 1, -1; Lambda_30^2 = mu^15 + 2 + mu^-15), the zeros of Lambda_30, and the
   vertical lines A_9 = 0 (mu = -1, primitive third and fifth roots of unity) *)
s0Points[m_] := Module[{ms = Exp[I Pi m/30], polys, rts, us},
   polys = Join[Table[Expand[mu^60 + 1 - jj[[2]] (mu^(30 + jj[[1]]) + mu^(30 - jj[[1]]))], {jj, {{5, -1}, {6, 1}, {10, 1}, {15, -1}}}],
     {mu^120 - mu^75 - mu^45 + 1, mu^60 + 1, mu + 1, mu^2 + mu + 1, mu^4 + mu^3 + mu^2 + mu + 1}];
   rts = Flatten[Table[mu /. NSolve[pp == 0, mu, WorkingPrecision -> 40], {pp, polys}]];
   us = Flatten[Table[Log[rr/ms] + 2 Pi I kk, {rr, rts}, {kk, -1, 1}]];
   N[Select[us, Abs[Im[#]] < 0.6 && Abs[Re[#]] < 5 &], 20]];
(* panels: {"line", a, b} (u = t) or {"arc", phiA, phiB} (u = r e^{i phi}, phi from phiA to phiB); bisection until the half-length in u is at most
   min(Lmax, dist(centre, S0)/kappa) *)
uOfPar[{typ_, a_, b_}, t_] := If[typ === "line", t, rDet Exp[I t]];
halfLen[{typ_, a_, b_}] := If[typ === "line", Abs[b - a]/2, rDet Abs[b - a]/2];
splitPanel[{typ_, a_, b_}] := {{typ, a, (a + b)/2}, {typ, (a + b)/2, b}};
buildMesh[m_, U_, kappa_, Lmax_] := Module[{S0 = s0Points[m], pieces, ok, out = {}, stack, p},
   (* exact endpoints (rationals, multiples of Pi), so that the pieces join exactly *)
   pieces = If[isSpecial[m], {{"line", -U, -rDet}, {"arc", Pi, 0}, {"line", rDet, U}}, {{"line", -U, U}}];
   ok[pan_] := Module[{cc = uOfPar[pan, (pan[[2]] + pan[[3]])/2], d},
     d = Min[Abs[S0 - N[cc, 20]]]; N[halfLen[pan]] <= Min[Lmax, d/kappa]];
   stack = pieces;
   While[stack =!= {}, p = First[stack]; stack = Rest[stack];
    If[ok[p], AppendTo[out, p], stack = Join[splitPanel[p], stack]]];
   <|"panels" -> out, "S0" -> S0, "nPanels" -> Length[out], "distPath" -> Min[Table[Min[Abs[S0 - N[uOfPar[pan, t], 20]]], {pan, out}, {t, {pan[[2]], (pan[[2]] + pan[[3]])/2}}]]|>];
glRule[n_, prec_] := glRule[n, prec] = Module[{g = NIntegrate`GaussRuleData[n, prec]}, {g[[1]], g[[2]]}];

(* ---------------------------------------- (E) moved to jet-quad.wl (the integrand, Newton, the margins, quadRay) ---------------------------------------- *)
