(* e7-orb.wls -- exact R_E7, STEP 1 (with the exact parts of STEP 3): the data at the orbifold point for Part B's eight chosen rays, the
   E7 analogue of the E6 write-up's lem:E6Iorb (i)-(iv) and tab:E6Iorb, computed EXACTLY and independently of op7; then the matrix
   R(q)[{k,m}, b(beta)] = m_beta sign<beta, v> q^(m - k0(b)) and its exact comparison with op7's stored R.
   Conventions: roots and weights in root coordinates; x-coordinates x_j = <alpha_j, X>, <c, X> = c . x; q-coordinates qx = x/(2 pi i);
   e^{<c, X'>} = zeta96^(96 c . qx) at torsion points.  v := (-1, 0, -2, 0, -1, 0, 0) (root coordinates; x-coordinates nV = Cart . v =
   (-2, 3, -4, 3, -2, 1, 2): op7's family line X'(s) = xi + s v); xi: qx = -marks/48.
   Part B (work/eki/e7lg-rays.wls v2): R_{k,m} = {mu = e^{i pi m/k} e^u, u real} on C_k: Lambda = mu^k + mu^-k = (-1)^m 2 cosh(k u),
   branch Lambda^h = e^{i pi h m} ((-1)^m Lambda)^h; the eight chosen rays = "chosen" of work/eki/data/e7lg-rays.m.
   (i)   the line: u_i(xi + s v) = u_i(xi) (i != 3) and u_3(xi) - u_3(xi + s v) = c E^12 + c' E^-12 (E = e^s), c c' = 1: exact identities of
         Laurent polynomials in E over Z[zeta96]; the line points X'_j := xi + (2 pi i (2j+1)/48) v (j = 0..23) lie over Lambda0 = (-1)^j 2,
         and Lambda(X'_j - u v) = (-1)^j 2 cosh 12u identically in u.
   (ii)  for each chosen ray {k, m} and EACH of the twelve line points X'_j over Lambda0 = (-1)^m 2: Phi_* := {beta : e^{<beta, X'_j>} = 1}
         = +-Phi_*^+, five (Lambda0 = 2) or three (Lambda0 = -2) mutually orthogonal positive roots, <beta, v> != 0, g := prod s_beta satisfies
         g v = -v (and g X'_j = X'_j, as beta.qx in Z).
   (iii) omega^-: the UNIQUE weight of the 56 with <omega, v> = -12/k and e^{<omega, X'_j>} = mu_* := e^{i pi m/k}; omega^+ likewise with
         +12/k; omega^+ = g omega^-; m_beta := -<omega^-, beta> in {-1, 0, 1}; sum_beta m_beta <beta, v> = 24/k.
   (iv)  the label b(beta) of the wall of beta at X'_j: the first-order slope along d of the critical value on that wall (local model at X'_j
         in ball arithmetic, the code of e7-start-theory.wls part (B)) meets exactly one certified slope ball V_b(0) of the FINAL run's
         start.m (its sha256 is the one the final assembly recorded) and misses the other seven.
   STEP 3, exact parts: the tail coefficient of (beta, X'_beta) is <beta, v>/12 (Lambda = (-1)^m 2 cosh 12u on the line), and |<beta, v>| = dim(b(beta))
         for every beta at every point, so A_0(b) = dim(b)/12 depends only on the label; the t = 0 sum rule sum_beta m_beta sign<beta,v> dim(b(beta)) = 24/k.
   R(q): R[{k,m}, b] = m_beta sign<beta, v> q^(m - k0(b)), written in op7's symbol qQ = q = e^{i pi h}, (beta = beta(k,m,b); k0 = 0 over +2, 1 over -2); the same row at all twelve line
         points (choice independence); EQUAL to op7's R; det R.
   CONTROLS (each must be detected): omega^+ in place of omega^-; m_beta with the opposite sign; a line point of the wrong parity; v + alpha_1
         in (i); a slope moved off its ball; the labels 3 and 3' exchanged. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
PJ = Global`TCProj; WK = Global`TCWork;
sha[f_] := FileHash[f, "SHA256", All, "HexString"];
Print["e7-orb.wls   ", DateString[]];
gd = Get[PJ <> "/scripts/data/e7/e7-group-data.m"]; orbF = Get[PJ <> "/scripts/data/e7/e7-orbits.m"];
{cart, marks, pos, irrNames, dims} = {"Cart", "marks", "posRoots", "irrNames", "dims"} /. gd;
roots = Join[pos, -pos]; orbs = "orbits" /. orbF; W56 = orbs[[6]]; Rts = "roots" /. orbF; W576 = orbs[[7]];
dimOf = AssociationThread[irrNames -> dims];
vR = {-1, 0, -2, 0, -1, 0, 0}; nV = cart . vR; dd = {1, 1, 1, 2, 3, 4, 5};
chk["v = (-1,0,-2,0,-1,0,0) (root coordinates) has x-coordinates (-2,3,-4,3,-2,1,2), op7's family line", nV === {-2, 3, -4, 3, -2, 1, 2}];
qxi = -marks/48;
partB = Get[WK <> "/eki/data/e7lg-rays.m"]; chosen = "chosen" /. partB;
Print["  Part B's chosen rays {k, m}: ", chosen];
chk["the chosen rays are eight rays {k, m} with k in {4, 6} and 0 <= m < 2k", Length[chosen] == 8 && AllTrue[chosen, MemberQ[{4, 6}, #[[1]]] && 0 <= #[[2]] < 2 #[[1]] &]];

(* ---------------- exact arithmetic in Q(zeta96) ---------------- *)
NC = 96; zz = \[FormalZ]; EE = \[FormalE]; phi = Cyclotomic[NC, zz];
redZ[p_] := PolynomialRemainder[Expand[p], phi, zz];
redL[p_] := Collect[Expand[p], EE, redZ];
mulL[a_, b_] := redL[a b];
expo[c_, q_] := Module[{e = NC c . q}, If[! IntegerQ[e], Print["non-integral exponent ", e, " for ", c]; Abort[]]; e];
Fpoly[{a1_, a2_, a3_, a4_, b1_, b2_, yy_}] := Module[{a11 = mulL[a1, a1], a12, a13, a22, a112, a1111, a111, e2, e3, e4},
   a12 = mulL[a1, a2]; a13 = mulL[a1, a3]; a22 = mulL[a2, a2]; a112 = mulL[a11, a2]; a1111 = mulL[a11, a11]; a111 = mulL[a11, a1];
   e2 = redL[(a11 - a2)/2]; e3 = redL[(a111 - 3 a12 + 2 a3)/6]; e4 = redL[(a1111 - 6 a112 + 3 a22 + 8 a13 - 6 a4)/24];
   {b1, redL[(mulL[b1, b1] - b2)/2 - b1], redL[e4 - e2], redL[e3 - a1], redL[e2 - 1], a1, redL[yy + 6 a1]}];
(* the power sums along the line X' = (point q) + s v: e^{<c, X'>} = zeta96^(96 c.q) E^(c.nV), E = e^s *)
lineSums[q_, vx_] := Module[{t},
   t[list_, p_] := redL[Total[zz^Mod[p expo[#, q], NC] EE^(p # . vx) & /@ list]];
   {t[W56, 1], t[W56, 2], t[W56, 3], t[W56, 4], redL[t[Rts, 1] + 7], redL[t[Rts, 2] + 7], t[W576, 1]}];

(* ---------------- (i) the line ---------------- *)
uLine = Fpoly[lineSums[qxi, nV]];
uXi = redZ /@ (uLine /. EE -> 1);
chk["(i) u(xi) = (-2, 3, -3, 0, 1, 0, 0) exactly (the orbifold point)", uXi === {-2, 3, -3, 0, 1, 0, 0}];
chk["(i) u_i(xi + s v) = u_i(xi) for i != 3, identically in s (exact Laurent polynomials in e^s over Z[zeta96])",
  AllTrue[{1, 2, 4, 5, 6, 7}, redL[uLine[[#]] - uXi[[#]]] === 0 &]];
lam3 = redL[uXi[[3]] - uLine[[3]]];
expsL = Union[Exponent[lam3, EE, List], -Exponent[lam3 /. EE -> 1/EE, EE, List]];
cP = redZ[Coefficient[lam3, EE, 12]]; cM = redZ[Coefficient[lam3, EE, -12]];
chk["(i) Lambda(xi + s v) = u_3(xi) - u_3(xi + s v) = c e^{12 s} + c' e^{-12 s} with c c' = 1 (so = 2 cosh 12(s - s0))",
  redL[lam3 - cP EE^12 - cM EE^-12] === 0 && redZ[cP cM - 1] === 0, "c = " <> ToString[InputForm[cP]] <> ", c' = " <> ToString[InputForm[cM]]];
lineOK[j_] := redZ[cP zz^Mod[24 (2 j + 1), NC] - (-1)^j] === 0 && redZ[cM zz^Mod[-24 (2 j + 1), NC] - (-1)^j] === 0;
chk["(i) the 24 line points X'_j = xi + 2 pi i (2j+1)/48 v lie over Lambda0 = (-1)^j 2, and Lambda(X'_j - u v) = (-1)^j 2 cosh 12u identically in u",
  AllTrue[Range[0, 23], lineOK]];
ctrl["(i) with v + alpha_1 in place of v the line is not in the family (u_1 not constant)",
  Module[{u2 = Fpoly[lineSums[qxi, cart . (vR + {1, 0, 0, 0, 0, 0, 0})]]}, redL[u2[[1]] - uXi[[1]]] =!= 0]];
ctrl["(i) the line point X'_0 is not over -2 (the parity is not vacuous)", Module[{j = 0}, redZ[cP zz^Mod[24 (2 j + 1), NC] - (-1)^(j + 1)] === 0] == False];
Print["  (i) done", tm[]];

(* ---------------- the local model (e7-start-theory.wls part (B), verbatim in substance) ---------------- *)
Get[PJ <> "/cluster/e7-track-final/work/route2e7/cert7/tracker/vt-arith.wl"]; $VTBits = 300;
blocks = {{W56, 1}, {W56, 2}, {W56, 3}, {W56, 4}, {Rts, 1}, {Rts, 2}, {W576, 1}}; add7 = {0, 0, 0, 0, 7, 7, 0};
zpow[a_Integer] := zz^Mod[a, NC];
Fsym[{a1_, a2_, a3_, a4_, b1_, b2_, yy_}] := Module[{e2 = (a1^2 - a2)/2, e3 = (a1^3 - 3 a1 a2 + 2 a3)/6, e4 = (a1^4 - 6 a1^2 a2 + 3 a2^2 + 8 a1 a3 - 6 a4)/24},
   {b1, (b1^2 - b2)/2 - b1, e4 - e2, e3 - a1, e2 - 1, a1, yy + 6 a1}];
Sv = Array[\[FormalS], 7]; gradSym = D[Fsym[Sv], {Sv}];
Sexact[q_] := Table[redZ[Total[zpow[blocks[[b, 2]] expo[#, q]] & /@ blocks[[b, 1]]] + add7[[b]]], {b, 7}];
dSexact[q_, V_] := Table[redZ[Total[(blocks[[b, 2]] (# . V) zpow[blocks[[b, 2]] expo[#, q]]) & /@ blocks[[b, 1]]]], {b, 7}];
d2Sexact[q_, V_] := Table[redZ[Total[(blocks[[b, 2]]^2 (# . V)^2 zpow[blocks[[b, 2]] expo[#, q]]) & /@ blocks[[b, 1]]]], {b, 7}];
gradAt[q_] := Module[{S = Sexact[q]}, Map[redZ, gradSym /. Thread[Sv -> S], {2}]];
toBall[p_] := Module[{cl = CoefficientList[p, zz]}, Fold[bAdd, {0, 0}, Table[If[cl[[l + 1]] === 0, {0, 0}, bScale[bCis2Pi[l/96], cl[[l + 1]]]], {l, 0, Length[cl] - 1}]]];
bsum[l_] := Fold[bAdd, {0, 0}, l];
ballSolve[M0_, rhs0_] := Module[{M = M0, r = rhs0, n = Length[M0], piv, f, x},
   Do[piv = k - 1 + First[Ordering[Table[-bAbsLow[M[[i, k]]], {i, k, n}], 1]];
    {M[[k]], M[[piv]]} = {M[[piv]], M[[k]]}; {r[[k]], r[[piv]]} = {r[[piv]], r[[k]]};
    If[bAbsLow[M[[k, k]]] == 0, Print["singular pivot"]; Return[$Failed, Module]];
    Do[f = bDiv[M[[i, k]], M[[k, k]]];
     Do[M[[i, j]] = bSub[M[[i, j]], bMul[f, M[[k, j]]]], {j, k, n}];
     r[[i]] = bSub[r[[i]], bMul[f, r[[k]]]], {i, k + 1, n}], {k, n}];
   x = ConstantArray[{0, 0}, n];
   Do[x[[i]] = bDiv[bSub[r[[i]], bsum[Table[bMul[M[[i, j]], x[[j]]], {j, i + 1, n}]]], M[[i, i]]], {i, n, 1, -1}];
   x];
up0 = Module[{g = gradAt[qxi], dS = dSexact[qxi, dd]}, Table[redZ[g[[i]] . dS], {i, 7}]];
slopesAt[q0_, walls_] := Module[{k = Length[walls], g = gradAt[q0], F, Jex, J, a, b},
   F = NullSpace[(# . cart) & /@ walls];
   Jex = Transpose[Join[Table[Module[{d2 = d2Sexact[q0, cart . walls[[l]]]}, Table[redZ[g[[i]] . d2/8], {i, 7}]], {l, k}],
      Table[Module[{d1 = dSexact[q0, cart . F[[mm]]]}, Table[redZ[g[[i]] . d1], {i, 7}]], {mm, Length[F]}]]];
   J = Map[toBall, Jex, {2}];
   a = ballSolve[J, Table[If[i == 3, {1, 0}, {0, 0}], {i, 7}]]; b = ballSolve[J, toBall /@ up0];
   If[a === $Failed || b === $Failed, Return[$Failed, Module]];
   Table[bNeg[bDiv[b[[l]], bNeg[a[[l]]]]], {l, k}]];

(* ---------------- the certified slope balls of the FINAL run (bound to its assembly) ---------------- *)
stF = PJ <> "/cluster/e7-track-final/results/start.m"; asmF = PJ <> "/cluster/e7-track-final/results/jobs/assembly.m";
ddF = PJ <> "/cluster/e7-track-final/work/route2e7/cert7/tracker/data/e7-defdata.m";
asm = Get[asmF]; st = Get[stF]; defd = Get[ddF];
chk["the final run's start.m is the file its certified assembly recorded (sha256), and the assembly is certified on (0, 6]",
  sha[stF] === asm["inputs"]["start"] && TrueQ[asm["certified"]] && asm["range"] === {0, 6}];
chk["the final run's definitions data are the pinned e7-defdata.m (sha256 371b13bb...)", sha[ddF] === "371b13bba8e72a6203bb413d71cd13dd907ed57434aef8f1b88810c5417d65f0"];
Vb = st["slopes"]; labT = defd["labels"];
chk["8 certified slope balls V_b(0), pairwise disjoint, labels " <> ToString[labT], Length[Vb] == 8 && AllTrue[Subsets[Range[8], {2}], bDisjoint[Vb[[#[[1]]]], Vb[[#[[2]]]]] &]];
cluster = AssociationThread[labT -> (If[MemberQ[{"2", "4", "2'"}, #], -2, 2] & /@ labT)];
labelOf[ball_] := Module[{hit = Select[Range[8], ! bDisjoint[ball, Vb[[#]]] &]}, If[Length[hit] == 1, labT[[hit[[1]]]], $Failed]];
k0Of[b_] := If[cluster[b] == 2, 0, 1];

(* ---------------- (ii)-(iv) for each chosen ray at each line point over its Lambda0 ---------------- *)
sRefl[beta_][x_] := x - (x . cart . beta) beta;
rayAt[{k_, m_}, j_, sgnConv_: -1, useMinus_: True] := Module[{q = qxi + (2 j + 1) nV/48, phiS, posS, pv, gfun, muE, wm, wp, w0, mb, sl, labs, eps, row, sheets},
   phiS = Select[roots, IntegerQ[# . q] &]; posS = Select[phiS, MemberQ[pos, #] &]; pv = posS . nV;
   gfun = Composition @@ (sRefl /@ posS);
   muE = 48 m/k;
   wm = Select[W56, # . nV == -12/k && Mod[expo[#, q] - muE, NC] == 0 &];
   wp = Select[W56, # . nV == 12/k && Mod[expo[#, q] - muE, NC] == 0 &];
   sheets = KeySort[Counts[(# . nV) & /@ Select[W56, Mod[expo[#, q] - muE, NC] == 0 &]]];
   If[Length[wm] != 1 || Length[wp] != 1, Return[<|"ok" -> False, "why" -> {Length[wm], Length[wp]}|>, Module]];
   w0 = If[useMinus, wm[[1]], wp[[1]]];
   mb = sgnConv (w0 . cart . #) & /@ posS;
   sl = slopesAt[q, posS];
   labs = If[sl === $Failed, ConstantArray[$Failed, Length[posS]], labelOf /@ sl];
   eps = mb Sign[pv];
   row = AssociationThread[irrNames -> ConstantArray[0, 8]];
   Do[If[mb[[i]] != 0 && StringQ[labs[[i]]], row[labs[[i]]] = row[labs[[i]]] + eps[[i]] Global`qQ^(m - k0Of[labs[[i]]])], {i, Length[posS]}];
   <|"ok" -> True, "k" -> k, "m" -> m, "j" -> j, "L0" -> (-1)^m 2, "posS" -> posS, "pv" -> pv, "orth" -> AllTrue[Subsets[posS, {2}], #[[1]] . cart . #[[2]] == 0 &],
     "gv" -> (gfun[vR] === -vR), "wm" -> wm[[1]], "wp" -> wp[[1]], "gw" -> (gfun[wm[[1]]] === wp[[1]]), "mb" -> mb, "sumRule" -> mb . pv, "labels" -> labs,
     "slopes" -> sl, "eps" -> eps, "row" -> Values[row], "sheets" -> sheets|>];
res = Table[Module[{js = Select[Range[0, 23], (-1)^# == (-1)^r[[2]] &]}, Table[rayAt[r, j], {j, js}]], {r, chosen}];
Print["  (ii)-(iv) at 8 rays x 12 line points done", tm[]];
flat = Flatten[res];
chk["(iii) at every line point over its Lambda0 each chosen ray has a UNIQUE omega^- (<omega, v> = -12/k, e^{<omega, X'_j>} = mu_*) and a unique omega^+",
  AllTrue[flat, TrueQ[#["ok"]] &]];
chk["(ii) Phi_*^+ has five (Lambda0 = 2) or three (Lambda0 = -2) mutually orthogonal roots, all with <beta, v> != 0",
  AllTrue[flat, Length[#["posS"]] == If[#["L0"] == 2, 5, 3] && TrueQ[#["orth"]] && FreeQ[#["pv"], 0] &]];
chk["(ii) g = prod s_beta maps v to -v (v lies in the span of Phi_*), and (iii) omega^+ = g omega^-", AllTrue[flat, TrueQ[#["gv"]] && TrueQ[#["gw"]] &]];
chk["(iii) m_beta = -<omega^-, beta> in {-1, 0, 1} and sum_beta m_beta <beta, v> = 24/k", AllTrue[flat, SubsetQ[{-1, 0, 1}, #["mb"]] && #["sumRule"] == 24/#["k"] &]];
chk["(iv) every wall slope meets exactly one certified ball V_b(0), of a label in the cluster of Lambda0",
  AllTrue[flat, AllTrue[#["labels"], StringQ] && AllTrue[#["labels"], Function[b, cluster[b] == #["L0"]]] && DuplicateFreeQ[#["labels"]] &]];
minSep = Min[Flatten[Table[Module[{c = sl[[1]]}, Table[If[labT[[i]] === labelOf[sl], Infinity, Abs[N[c - Vb[[i, 1]]]]], {i, 8}]], {r, flat}, {sl, r["slopes"]}]]];
Print["  smallest distance from a wall slope (centre) to another label's ball centre: ", N[minSep, 6]];
chk["STEP 3: |<beta, v>| = dim(b(beta)) for every beta at every point, so the tail coefficient |<beta, v>|/12 = dim(b)/12 depends only on the label",
  AllTrue[flat, Abs[#["pv"]] === (dimOf /@ #["labels"]) &]];
chk["STEP 3: the t = 0 sum rule sum_beta m_beta sign<beta, v> dim(b(beta)) = 24/k at every point", AllTrue[flat, #["eps"] . (dimOf /@ #["labels"]) == 24/#["k"] &]];
chk["CHOICE INDEPENDENCE: for each ray the row of R is the same at all twelve line points over its Lambda0", AllTrue[res, Length[Union[#[[All, "row"]]]] == 1 &]];
Rq = Table[r[[1, "row"]], {r, res}];
detR = Factor[Det[Rq]];
Print["  R(q) (rows: Part B's chosen rays ", chosen, "; columns ", irrNames, "): ", InputForm[Rq], ";  det R = ", InputForm[detR]];
op7 = Get[WK <> "/route2e7/op7/route2e7-op.m"];
op7R = op7["R"];   (* the polynomial variable is op7's qQ = q = e^{i pi h} (a Module-local q would capture Global`q) *)
chk["R(q) EQUALS op7's R exactly (64 entries), with op7's column order " <> ToString[op7["Rcolumns"]], op7["Rcolumns"] === irrNames && Expand[Rq - op7R] === ConstantArray[0, {8, 8}]];
chk["det R = 16 q^22 (as op7; R invertible for every h)", Expand[detR - 16 Global`qQ^22] === 0];
(* the table at the first line point of each ray *)
Do[Module[{r = res[[i, 1]]}, Print["  ray {", r["k"], ", ", r["m"], "}: Lambda0 = ", r["L0"], ", line point j = ", r["j"], ", omega^- = ", r["wm"], ", omega^+ = ", r["wp"],
    ", local sheets at (mu_*, Lambda0) by <omega, v>: ", r["sheets"]];
   Do[Print["      beta = ", r["posS"][[l]], ": label ", r["labels"][[l]], ", m_beta = ", r["mb"][[l]], ", <beta, v> = ", r["pv"][[l]]], {l, Length[r["posS"]]}]], {i, 8}];
(* ---------------- controls ---------------- *)
ctrlR[f_] := Table[f[r], {r, chosen}];
ctrl["omega^+ in place of omega^- changes R", Module[{R2 = Table[rayAt[r, Select[Range[0, 23], (-1)^# == (-1)^r[[2]] &][[1]], -1, False]["row"], {r, chosen}]}, Expand[R2 - op7R] =!= ConstantArray[0, {8, 8}]]];
ctrl["m_beta with the opposite sign convention (+<omega^-, beta>) changes R", Module[{R2 = Table[rayAt[r, Select[Range[0, 23], (-1)^# == (-1)^r[[2]] &][[1]], +1, True]["row"], {r, chosen}]}, Expand[R2 - op7R] =!= ConstantArray[0, {8, 8}]]];
ctrl["a line point of the wrong parity gives no admissible data for ray {4, 0}", Module[{r = rayAt[{4, 0}, 1]}, ! TrueQ[r["ok"]] || ! AllTrue[r["labels"], Function[b, StringQ[b] && cluster[b] == 2]]]];
ctrl["a wall slope moved by 10^6 meets no certified ball", labelOf[bAdd[flat[[1, "slopes", 1]], {10^6, 0}]] === $Failed];
ctrl["the labels 3 and 3' exchanged change R", Module[{sw = Rq /. {}}, Module[{R2 = Rq[[All, {1, 2, 3, 4, 5, 7, 6, 8}]]}, Expand[R2 - op7R] =!= ConstantArray[0, {8, 8}]]]];
Put[<|"note" -> "e7-orb.wls: exact data at the orbifold point for Part B's chosen rays (E7 analogue of lem:E6Iorb), R(q), det R",
   "chosen" -> chosen, "columns" -> irrNames, "R" -> Rq, "detR" -> detR, "lineCoef" -> {cP, cM},
   "table" -> Table[KeyDrop[res[[i, 1]], {"slopes"}], {i, 8}], "allPoints" -> Map[KeyDrop[#, {"slopes"}] &, res, {2}],
   "startSha" -> sha[stF], "checks" -> {nPass, nFail}|>, WK <> "/route2e7/rE7/data/e7-orb.m"];
Print[""]; Print["=== SUMMARY", tm[]]; Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"], Print["SOME CHECKS FAILED"]; Exit[1]];
