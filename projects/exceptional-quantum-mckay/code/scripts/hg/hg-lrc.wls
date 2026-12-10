#!/usr/bin/env wolframscript
(* hg-lrc.wls GROUP -- the partial large-radius stratum LR_C for GROUP in {e6, e7, e8}: Q_j -> 0 for j != 3 (the node),
   Q := Q_3 kept, from the Bryan-Gholampour structure constants eq:cres at lambda = nu alone.
     L1  in the localised basis (P_p, 1_C, omega_C), transported through the restriction maps of lem:E6Ifixed (psiAt, psiC
         of the fixed-locus files), the product on LR_C is block diagonal: P_p * P_p = P_p, P_p * (anything else) = 0,
         1_C the unit of the curve block, omega_C * omega_C = A 1_C + B omega_C with A = 4 nu^2 Q/(1-Q), B = -4 nu Q/(1-Q),
         exactly in Q; at Q = 0 everything is classical (omega_C^2 = 0).
     L2  the curve block is semisimple for Q != 0: eigenvalues of omega_C* are +-2 nu sqrt(Q)/(1 +- sqrt(Q)); the canonical
         coordinates u_+- = 4 nu log(1 +- sqrt(Q)) (+ the unit direction), u_+ - u_- = 4 nu log((1+sqrt Q)/(1-sqrt Q)) =
         8 nu sqrt(Q)(1 + O(Q)); the eigenvalues of E_3|_C * are 2 nu - 2 omega_+-, consistent with dQ/Q = -2 dx_3.
     L3  the node chart lambda = (1 - w)(1 - Q/w) of lem:E6Ilevi(d) has critical values (1 -+ sqrt Q)^2: 2 nu log of them
         are the same u_+- (TypeDCRC lem:LRC_semisimple from the mirror).
   Controls: keeping a non-node Q_j instead (the A1 arm) leaves omega_C nilpotent (not semisimple); E_3|_C with the wrong
   sign of omega_C changes the splitting.
   Run:  bash scripts/run-wl-tc.sh 1200 work/hg/scripts/hg-lrc.wls e6 > work/hg/logs/hg-lrc-e6.log 2>&1                 *)

Get[FileNameJoin[{DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "hg-lib.wl"}]];
grp = If[Length[$ScriptCommandLine] >= 2, $ScriptCommandLine[[2]], "e6"];
If[! MemberQ[{"e6", "e7", "e8"}, grp], Print["FAIL  usage: hg-lrc.wls e6|e7|e8"]; Exit[2]];
Print["hg-lrc.wls ", grp, "   ", DateString[]];
gRel = "data/" <> grp <> "/" <> grp <> "-group-data.m"; gd = hgGet[gRel]; Print["  input ", gRel, "  sha256 ", hgSha[gRel]];
fRel = <|"e6" -> "e6-iritani/data/e6i/data/e6lg-fix.m", "e7" -> "e7-iritani/data/eki/data/e7lg-fix.m", "e8" -> "e8-iritani/data/eki/data/e8lg-fix.m"|>[grp];
fd = hgGet[fRel]; Print["  input ", fRel, "  sha256 ", hgSha[fRel]];
Cart = "Cart" /. gd; roots = "posRoots" /. gd; Gord = Total["clSize" /. gd]; n = Length[Cart];
psiAt = "psiAt" /. fd; psiC = "psiC" /. fd; pts = "pts" /. fd; wts = "weights" /. fd; etaZ = "etaZ" /. fd;
np = Length[psiAt]; node = 3; armA1 = <|"e6" -> 6, "e7" -> 7, "e8" -> 8|>[grp];
Print["  rank ", n, ", |G| = ", Gord, ", ", Length[roots], " positive roots, ", np, " isolated points ", pts[[All, 1]], ", node E_", node];
chk["the positive roots are " <> ToString[Length[roots]] <> " = (|G| + rank... ) consistent: their number is the number of reflections of the Weyl group",
  Length[roots] == <|"e6" -> 36, "e7" -> 63, "e8" -> 120|>[grp]];
chk["the node E_3 is the trivalent node of the Cartan matrix (three neighbours) and E_" <> ToString[armA1] <> " is its A1 arm",
  Count[Cart[[node]], -1] == 3 && Cart[[node, armA1]] == -1 && Count[Cart[[armA1]], -1] == 1];
chk["restriction data: E_3|_C = 2 nu 1_C - 2 omega_C, the three neighbours restrict to omega_C, the others to 0 on C",
  psiC[[node]] == {2 nu, -2} && And @@ Table[psiC[[i]] == If[Cart[[node, i]] == -1, {0, 1}, {0, 0}], {i, Complement[Range[n], {node}]}]];

(* ---- the product on H(Z) = <1, E_1..E_n> on the stratum: only beta = alpha_j (j = node) keeps its Theta ---- *)
Theta[Q_] := (1 + Q)/(1 - Q);
prodStr[jkeep_] := Module[{c0, ck},
   c0 = Table[-nu^2 Gord Cart[[i, j]], {i, n}, {j, n}];                                    (* unit component, eq:cres *)
   ck = Table[nu Sum[Module[{a = Cart . b}, a[[i]] a[[j]] If[b == UnitVector[n, jkeep], Theta[Q], 1] b[[k]]], {b, roots}], {i, n}, {j, n}, {k, n}];
   {c0, ck}];
(* restriction map rho: H(Z) -> L = C(nu)^np (+) C(nu)^2, columns = rho(1), rho(E_1), ..., rho(E_n) *)
rhoCol[i_] := If[i == 0, Join[ConstantArray[1, np], {1, 0}], Join[psiAt[[All, i]], psiC[[i]]]];
Mrho = Transpose[Table[rhoCol[i], {i, 0, n}]];
chk["the restriction map H(Z) -> (points) (+) H(C) is an isomorphism (det != 0)", Simplify[Det[Mrho]] =!= 0];
Minv = Simplify[Inverse[Mrho]];
(* multiplication in H(Z): vectors in the basis (1, E_1..E_n) *)
mulH[u_, v_, str_] := Module[{c0 = str[[1]], ck = str[[2]], r},
   r = ConstantArray[0, n + 1];
   r[[1]] = u[[1]] v[[1]] + Sum[u[[i + 1]] v[[j + 1]] c0[[i, j]], {i, n}, {j, n}];
   Do[r[[k + 1]] = u[[1]] v[[k + 1]] + v[[1]] u[[k + 1]] + Sum[u[[i + 1]] v[[j + 1]] ck[[i, j, k]], {i, n}, {j, n}], {k, n}];
   r];
(* the product on L transported: e_a * e_b = rho(rho^-1 e_a * rho^-1 e_b) *)
tableL[str_] := Table[Simplify[Mrho . mulH[Minv[[All, a]], Minv[[All, b]], str]], {a, np + 2}, {b, np + 2}];

(* ============================== L1 ============================== *)
section["L1  the product on LR_C in the localised basis"];
str = prodStr[node]; TL = tableL[str];
iC1 = np + 1; iCw = np + 2;
ok1 = And @@ Flatten[Table[Simplify[TL[[p, pp]] - If[p == pp, UnitVector[np + 2, p], 0 UnitVector[np + 2, p]]] == ConstantArray[0, np + 2], {p, np}, {pp, np}]];
ok2 = And @@ Flatten[Table[Simplify[TL[[p, c]]] == ConstantArray[0, np + 2] && Simplify[TL[[c, p]]] == ConstantArray[0, np + 2], {p, np}, {c, {iC1, iCw}}]];
chk["P_p * P_p = P_p and P_p * P_p' = 0 (p != p'): the isolated points are orthogonal idempotents, classical, no Q", ok1];
chk["P_p * 1_C = P_p * omega_C = 0: no mixing between the points and the curve on LR_C", ok2];
chk["1_C * 1_C = 1_C, 1_C * omega_C = omega_C: 1_C is the unit of the curve block",
  Simplify[TL[[iC1, iC1]]] == UnitVector[np + 2, iC1] && Simplify[TL[[iC1, iCw]]] == UnitVector[np + 2, iCw] && Simplify[TL[[iCw, iC1]]] == UnitVector[np + 2, iCw]];
ww = Simplify[TL[[iCw, iCw]]];
AA = ww[[iC1]]; BB = ww[[iCw]];
Print["  omega_C * omega_C = (", Simplify[AA], ") 1_C + (", Simplify[BB], ") omega_C  (+ nothing at the points: ", Simplify[ww[[;; np]]], ")"];
chk["omega_C * omega_C = A 1_C + B omega_C with A = 4 nu^2 Q/(1-Q), B = -4 nu Q/(1-Q), exactly in Q, and no component at the points",
  Simplify[AA - 4 nu^2 Q/(1 - Q)] === 0 && Simplify[BB + 4 nu Q/(1 - Q)] === 0 && Simplify[ww[[;; np]]] == ConstantArray[0, np]];
chk["at Q = 0 the whole table is the classical one (omega_C^2 = 0; the restriction map is a ring map for the cup product)",
  Simplify[AA /. Q -> 0] === 0 && Simplify[BB /. Q -> 0] === 0];
chk["the unit component of eq:cres, -nu^2 |G| <alpha_i, alpha_j>, is what makes E_i E_j restrict correctly (it is used above): E_2 E_2|_C = omega_C^2 = 0 classically",
  Module[{s0 = prodStr[node] /. Q -> 0, e2}, e2 = Mrho . mulH[Minv[[All, 1 + 2]] /. Q -> 0, Minv[[All, 1 + 2]] /. Q -> 0, s0]; Simplify[e2[[iC1 ;; iCw]]] == {0, 0}]];

(* ============================== L2 ============================== *)
section["L2  semisimplicity and the splitting of the canonical coordinates"];
(* s := sqrt(Q), 0 < s < 1; everything below is rational in s *)
Mw = {{0, AA}, {1, BB}} /. Q -> s^2;        (* omega_C * on (1_C, omega_C): columns = images of 1_C, omega_C *)
evs = Simplify[Eigenvalues[Mw], s > 0];
ev1 = 2 nu s/(1 + s); ev2 = -2 nu s/(1 - s);
sameSet[a_, b_] := (Simplify[a[[1]] - b[[1]]] === 0 && Simplify[a[[2]] - b[[2]]] === 0) || (Simplify[a[[1]] - b[[2]]] === 0 && Simplify[a[[2]] - b[[1]]] === 0);
chk["eigenvalues of omega_C * are +-2 nu s/(1 +- s), s = sqrt(Q), distinct for 0 < s < 1: the curve block is semisimple on LR_C",
  sameSet[evs, {ev1, ev2}] && Simplify[ev1 - ev2] =!= 0];
chk["the minimal polynomial x^2 - B x - A has discriminant B^2 + 4A = 16 nu^2 Q/(1-Q)^2, nonzero for Q != 0",
  Simplify[BB^2 + 4 AA - 16 nu^2 Q/(1 - Q)^2] === 0];
up = 4 nu Log[1 + s]; um = 4 nu Log[1 - s];
chk["canonical coordinates: d u_+-/d log Q = the eigenvalues (d log Q = 2 ds/s), with u_+- = 4 nu log(1 +- s)",
  Simplify[(s/2) D[up, s] - ev1] === 0 && Simplify[(s/2) D[um, s] - ev2] === 0];
chk["u_+ - u_- = 4 nu log((1 + s)/(1 - s)) = 8 nu s (1 + s^2/3 + s^4/5 + ...), i.e. 8 nu sqrt(Q)(1 + Q/3 + Q^2/5 + ...)",
  Simplify[up - um - 4 nu Log[(1 + s)/(1 - s)], 0 < s < 1] === 0 &&
  Simplify[Normal[Series[(up - um)/(8 nu s), {s, 0, 4}]] - (1 + s^2/3 + s^4/5)] === 0];
ME3 = 2 nu IdentityMatrix[2] - 2 Mw;
chk["E_3|_C * = 2 nu - 2 omega_C * has eigenvalues 2 nu - 2 omega_+-: with dQ/Q = -2 dx_3 (Cartan row 3) and d u/d t^0 = 1 this is d u_+-/d x_3",
  sameSet[Simplify[Eigenvalues[ME3], s > 0], {2 nu - 2 ev1, 2 nu - 2 ev2}]];
chk["the Cartan row of the node gives <alpha_3, X> = 2 x_3 - (neighbours), so Q_3 = e^{-<alpha_3,X>} has d log Q_3/d x_3 = -2", Cart[[node, node]] == 2];
chk["the curve-block metric of the fixed-locus file: eta(1_C,1_C) = 1/(2 nu^2), eta(1_C,omega_C) = 1/(2 nu), eta(omega_C,omega_C) = 0",
  Simplify[etaZ[[iC1, iC1]] - 1/(2 nu^2)] === 0 && Simplify[etaZ[[iC1, iCw]] - 1/(2 nu)] === 0 && Simplify[etaZ[[iCw, iCw]]] === 0];

(* ============================== L3 ============================== *)
section["L3  the node chart of lem:E6Ilevi(d): lambda = (1 - w)(1 - Q/w)"];
lam = (1 - w) (1 - s^2/w);            (* Q = s^2 *)
crit = w /. Solve[D[lam, w] == 0, w];
cv = Factor[lam /. w -> #] & /@ crit;
chk["critical points w = +-s = +-sqrt(Q), critical values (1 -+ s)^2", sameSet[crit, {s, -s}] && sameSet[cv, {(1 - s)^2, (1 + s)^2}]];
chk["2 nu log of the critical values are the canonical coordinates u_+- of L2 (as a set): the critical values are exp(u_+-/(2 nu))",
  sameSet[cv, Simplify[Exp[{up, um}/(2 nu)]]]];

(* ============================== controls ============================== *)
section["controls"];
ctrl["keeping Q_" <> ToString[armA1] <> " (the A1 arm) instead of Q_3: omega_C * omega_C stays 0 (nilpotent), the curve block is not semisimple",
  Module[{T2 = tableL[prodStr[armA1]], w2}, w2 = Simplify[T2[[iCw, iCw]]]; Simplify[w2[[iC1]]] === 0 && Simplify[w2[[iCw]]] === 0]];
ctrl["E_3|_C = 2 nu 1_C + 2 omega_C (wrong sign): the computed A, B are not the ones of L1",
  Module[{psiC2 = psiC, Mrho2, Minv2, T2, w2}, psiC2[[node]] = {2 nu, 2};
    Mrho2 = Transpose[Table[If[i == 0, Join[ConstantArray[1, np], {1, 0}], Join[psiAt[[All, i]], psiC2[[i]]]], {i, 0, n}]]; Minv2 = Simplify[Inverse[Mrho2]];
    T2 = Table[Simplify[Mrho2 . mulH[Minv2[[All, a]], Minv2[[All, b]], str]], {a, {iCw}}, {b, {iCw}}]; w2 = T2[[1, 1]];
    ! (Simplify[w2[[iC1]] - 4 nu^2 Q/(1 - Q)] === 0 && Simplify[w2[[iCw]] + 4 nu Q/(1 - Q)] === 0)]];

finish["hg-lrc " <> grp];
