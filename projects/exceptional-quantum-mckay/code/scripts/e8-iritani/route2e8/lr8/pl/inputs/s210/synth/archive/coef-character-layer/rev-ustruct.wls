(* rev-ustruct.wls : S2.10 rigour review, role coef (11 Oct 2026).  EXACT check of the character layer of the E8 coefficient pipeline,
   written from scratch (only the Cartan matrix, the marks and uDims are read from scripts/data/e8/e8-group-data.m; the library e8coef-lib.wl is
   loaded only to compare WITH it):
   (A1) the positive roots generated from the Cartan matrix; |W| by Macdonald's formula prod (ht+1)/ht = 696729600;
   (A2) the dominant-weight multiplicities of all eight fundamental representations V(omega_i) by FREUDENTHAL's formula; the Weyl dimension
        formula reproduces uDims; every multiplicity a positive integer (so u_i = S(omega_i) + sum_{mu < omega_i} m_mu S(mu): UNITRIANGULAR with
        POSITIVE integer coefficients, and |u_i| <= dim_i on the compact torus);
   (A3) the library's weight tables (e8wW rows, block types, multiplicities of the 248, 3875, 147250) are the true weight systems;
   (A4) my transcription of E8TrFundFormulas (the library's e8cuSer) agrees with the library's code mod p at random points (so it is the same
        polynomial map); then the formulas, evaluated EXACTLY in Z[P]^W (x) Q on the power sums psi^k of the true characters, give EXACTLY the
        Freudenthal characters of V(omega_1..8): the recipe's u_i ARE the fundamental characters (integral, unitriangular, positive);
   (A5) q-exponent range of u_i along d: [-<omega_i,d>, <omega_i,d>] = +-(68,134,199,162,123,83,42,101); u(xi) = (1,3,0,3,-3,3,-2,-2) exactly in
        Q(zeta120) from my own weight systems.
   ASCII only.  One PASS/FAIL line per check; controls must be detected; exit 1 on any failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_, info_: ""] := Module[{ok = (c === True)}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l, If[info === "", "", "   [" <> ToString[info] <> "]"]]; ok];
ctrl[l_, detected_] := Module[{ok = (detected === True)}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
endRun[] := (Print[""]; Print["=== SUMMARY", tm[]]; Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
here = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
workDir = ParentDirectory[ParentDirectory[ParentDirectory[here]]];
treeDir = ParentDirectory[workDir];
Print["rev-ustruct.wls  ", DateString[], "  ", $Version, ";  tree ", treeDir];
gd = Get[FileNameJoin[{treeDir, "scripts", "data", "e8", "e8-group-data.m"}]];
{Cart, marks, posRootsGD, uDims} = {"Cart", "marks", "posRoots", "uDims"} /. gd;
Cinv = Inverse[Cart];
dd = {2, 1, 1, 2, 1, 1, 1, 3};
(* ---------------- (A1) the root system from the Cartan matrix ---------------- *)
edges = Sort[Sort /@ Position[UpperTriangularize[Cart, 1], -1]];
chk["(A1) Cart is the E8 Cartan matrix of the chain 1-2-3-4-5-6-7 with node 8 on node 3 (symmetric, diagonal 2, det 1)",
  Cart === Transpose[Cart] && Diagonal[Cart] === ConstantArray[2, 8] && Det[Cart] == 1 && edges === {{1, 2}, {2, 3}, {3, 4}, {3, 8}, {4, 5}, {5, 6}, {6, 7}} &&
   Count[Flatten[Cart], -1] == 14 && Count[Flatten[Cart], 0] == 64 - 8 - 14, edges];
roots = IdentityMatrix[8]; fr = roots;
While[fr =!= {}, Module[{nw = {}},
   Do[Do[If[b . Cart[[All, i]] == -1, AppendTo[nw, b + UnitVector[8, i]]], {i, 8}], {b, fr}];
   nw = Complement[DeleteDuplicates[nw], roots]; roots = Join[roots, nw]; fr = nw]];
posC = roots; posDL = (Cart . #) & /@ posC; ht = Total /@ posC;
chk["(A1) 120 positive roots generated from Cart (beta + alpha_i a root iff (beta, alpha_i) = -1); the same set as posRoots of the group data; highest root = marks",
  Length[posC] == 120 && Sort[posC] === Sort[posRootsGD] && Max[ht] == Total[marks] && MemberQ[posC, marks]];
ordW = Times @@ ((ht + 1)/ht);
chk["(A1) |W(E8)| by Macdonald's formula prod_{alpha > 0} (ht+1)/ht = 696729600", ordW == 696729600, ordW];
ordWJ[J_] := Times @@ (((# + 1)/#) & /@ Total /@ Select[posC, SubsetQ[J, Flatten[Position[#, _?Positive]]] &]);
orbSize[mu_] := ordW/ordWJ[Flatten[Position[mu, 0]]];
ip[x_, y_] := x . Cinv . y;
rhoDL = ConstantArray[1, 8];
weylDim[lam_] := Times @@ Table[((lam + rhoDL) . c)/(rhoDL . c), {c, posC}];
domM[X0_] := Module[{X = X0, neg},
   While[Min[X] < 0, Do[neg = (X[[All, i]] - Abs[X[[All, i]]])/2; X = X - Outer[Times, neg, Cart[[i]]], {i, 8}]]; X];
orbitDL[mu_] := Module[{seen = <|mu -> True|>, f = {mu}, nw},
   While[f =!= {}, nw = DeleteDuplicates[Join @@ Table[(# - #[[i]] Cart[[i]]) & /@ f, {i, 8}]];
    nw = Select[nw, ! KeyExistsQ[seen, #] &]; Scan[(seen[#] = True) &, nw]; f = nw]; Keys[seen]];
chk["(A1) orbit sizes by |W|/|W_J|: omega_7 240, omega_1 2160, omega_6 6720, omega_8 17280, and they equal the generated orbits",
  Table[orbSize[UnitVector[8, i]], {i, {7, 1, 6, 8}}] === {240, 2160, 6720, 17280} && Table[Length[orbitDL[UnitVector[8, i]]], {i, {7, 1, 6, 8}}] === {240, 2160, 6720, 17280}];
ctrl["(A1) a wrong root (alpha_1 + alpha_3, not a root) is not in the generated set", ! MemberQ[posC, UnitVector[8, 1] + UnitVector[8, 3]]];
Print["  root system done", tm[]];
(* ---------------- (A2) Freudenthal ---------------- *)
freud[lam_] := Module[{dset = <|lam -> True|>, f = {lam}, nw, ds, dep, mult = <||>, lr2 = ip[lam + rhoDL, lam + rhoDL]},
   While[f =!= {}, nw = Select[DeleteDuplicates[Flatten[Outer[Subtract, f, posDL, 1], 1]], Min[#] >= 0 &];
    nw = Select[nw, ! KeyExistsQ[dset, #] &]; Scan[(dset[#] = True) &, nw]; f = nw];
   ds = Keys[dset]; dep = Total[Cinv . (lam - #)] & /@ ds; ds = ds[[Ordering[dep]]];
   mult[lam] = 1;
   Do[If[mu =!= lam, Module[{s = 0, k = 1, act = Range[120], V, Dm, ms},
       While[act =!= {},
        V = Table[mu + k posDL[[a]], {a, act}]; Dm = domM[V]; ms = (Lookup[mult, Key[#], 0] &) /@ Dm;
        s += Sum[ms[[r]] (V[[r]] . posC[[act[[r]]]]), {r, Length[act]}];
        act = Pick[act, Unitize[ms], 1]; k++];
       mult[mu] = 2 s/(lr2 - ip[mu + rhoDL, mu + rhoDL])]], {mu, ds}];
   mult];
chi = Table[Module[{m = freud[UnitVector[8, i]]}, Print["  V(omega_", i, "): ", Length[m], " dominant weights", tm[]]; m], {i, 8}];
chk["(A2) every Freudenthal multiplicity is a positive integer (all eight representations)", AllTrue[Flatten[Values /@ chi], IntegerQ[#] && # > 0 &]];
dimSum = Table[Total[KeyValueMap[#2 orbSize[#1] &, chi[[i]]]], {i, 8}];
chk["(A2) sum_mu m_mu |W mu| = the Weyl dimension of V(omega_i) = uDims (3875, 6696000, 6899079264, 146325270, 2450240, 30380, 248, 147250)",
  dimSum === uDims && Table[weylDim[UnitVector[8, i]], {i, 8}] === uDims, dimSum];
ctrl["(A2) one multiplicity of V(omega_3) raised by 1 breaks the dimension sum", Module[{c = chi[[3]], k}, k = Last[Keys[c]]; c[k] = c[k] + 1; Total[KeyValueMap[#2 orbSize[#1] &, c]] != uDims[[3]]]];
lowerQ[i_] := AllTrue[Keys[chi[[i]]], Module[{r = Cinv . (UnitVector[8, i] - #)}, VectorQ[r, IntegerQ] && Min[r] >= 0] &];
chk["(A2) UNITRIANGULAR: for every i the dominant weights of u_i are omega_i (coefficient 1) and weights mu < omega_i (omega_i - mu in Q_+, integer root coordinates)",
  AllTrue[Range[8], chi[[#]][UnitVector[8, #]] === 1 && lowerQ[#] &]];
Print["  248: ", chi[[7]], ";  3875: ", chi[[1]], ";  147250: ", chi[[8]]];
(* ---------------- (A3) the library's weight tables ---------------- *)
Get[FileNameJoin[{workDir, "route2e8", "coef", "e8coef-lib.wl"}]];
chk["(A3) the library loaded and its own checks pass (e8wOK, e8cOK)", TrueQ[e8wOK] && TrueQ[e8cOK]];
rowsDL = e8wW . Transpose[Cart];   (* rows: Dynkin labels of the root-coordinate rows *)
domRows = domM[rowsDL];
repOf = <|240 -> UnitVector[8, 7], 2160 -> UnitVector[8, 1], 6720 -> UnitVector[8, 6], 17280 -> UnitVector[8, 8]|>;
chk["(A3) every row of e8wW lies in the W-orbit of its block's representative (240 roots -> omega_7, 2160 -> omega_1, 6720 -> omega_6, 17280 -> omega_8), rows distinct, block sizes = orbit sizes",
  AllTrue[Keys[repOf], Function[s, AllTrue[domRows[[e8wRange[s]]], # === repOf[s] &]]] && DuplicateFreeQ[e8wW] && Table[Length[e8wRange[s]], {s, Keys[repOf]}] === {240, 2160, 6720, 17280}];
chk["(A3) the library's representatives (columns of Cinv in root coordinates) are omega_7, omega_1, omega_6, omega_8", Table[Cart . e8wRep[s], {s, Keys[repOf]}] === Values[repOf]];
trueMult[i_, s_] := Lookup[chi[[i]], Key[If[s == 0, ConstantArray[0, 8], repOf[s]]], 0];
chk["(A3) the library's multiplicities are the Freudenthal ones: 248 = V(omega_7): (0 8, roots 1); 3875 = V(omega_1): (35, 7, 1); 147250 = V(omega_8): (370, 111, 29, 6, 1)",
  e8cM248 === {trueMult[7, 0], trueMult[7, 240]} && e8cM3875 === {trueMult[1, 0], trueMult[1, 240], trueMult[1, 2160]} &&
   e8cM147 === {trueMult[8, 0], trueMult[8, 240], trueMult[8, 2160], trueMult[8, 6720], trueMult[8, 17280]} && Length[chi[[7]]] == 2 && Length[chi[[1]]] == 3 && Length[chi[[8]]] == 5];
ctrl["(A3) the 6720 block compared with omega_1 instead of omega_6 fails", ! AllTrue[domRows[[e8wRange[6720]]], # === UnitVector[8, 1] &]];
Print["  library tables checked", tm[]];
(* ---------------- (A4) the formulas ---------------- *)
vars = {A1, A2, A3, A4, A5, B1, B2, C1};
Fpoly = {B1, B1 + (B1^2 - B2)/2 - B1 A1 + C1,
   (A1^5 - 20 A1^4 - 10 A1^3 A2 + 120 A1^3 - 20 A2 A3 + 60 A1^2 A2 + 20 A1^2 A3 - 240 A1^2 + 120 A1 - 120 A1 A2 + 15 A1 A2^2 - 40 A1 A3 - 30 A1 A4 + 24 A5)/120,
   (A1^4 - 12 A1^3 - 6 A1^2 A2 + 36 A1^2 + 12 A1 A2 + 8 A1 A3 - 24 A1 + 3 A2^2 - 12 A2 - 6 A4)/24,
   (A1^3 - 6 A1^2 - 3 A1 A2 + 6 A1 + 2 A3)/6, (A1^2 - 2 A1 - A2)/2, A1, C1};
evalModP[F_, r_, p_] := Module[{t = Together[F /. Thread[vars -> r]]}, Mod[Numerator[t] PowerMod[Denominator[t], -1, p], p]];
pT = e8cBoundData["primes"][[3]]; e8cSetPrime[pT];
SeedRandom[20261011];
pts = Table[RandomInteger[{1, pT - 1}, 8], {6}];
libVals = Table[e8cuSer[List /@ r[[1 ;; 5]], List /@ r[[6 ;; 7]], {{r[[8]]}}][[All, 1]], {r, pts}];
myVals = Table[evalModP[#, r, pT] & /@ Fpoly, {r, pts}];
chk["(A4) my transcription of E8TrFundFormulas equals the library's e8cuSer mod p = " <> ToString[pT] <> " at 6 random points (a wrong polynomial of degree <= 5 passes with probability <= (5/p)^6)", libVals === myVals];
ctrl["(A4) the transcription with -31 A1 A4 instead of -30 A1 A4 in u_3 differs from the library", Module[{F3 = Fpoly[[3]] - A1 A4/120}, Table[evalModP[F3, r, pT], {r, pts}] =!= libVals[[All, 3]]]];
(* the exact algebra: elements = Associations (dominant weight in Dynkin labels -> coefficient of the orbit sum) *)
zero8 = ConstantArray[0, 8];
fullOf[f_] := Module[{W = {}, M = {}}, KeyValueMap[Function[{mu, m}, Module[{o = orbitDL[mu]}, W = Join[W, o]; M = Join[M, ConstantArray[m, Length[o]]]]], f]; {W, M}];
mulB[{W_, M_}, g_] := Module[{gk = Keys[g], cand, res = <||>},
   If[g === <|zero8 -> 1|>, Module[{sel = (Min[#] >= 0 &) /@ W}, Return[Association[Thread[Pick[W, sel] -> Pick[M, sel]]], Module]]];
   cand = DeleteDuplicates[domM[Flatten[Outer[Plus, gk, W, 1], 1]]];
   Do[Module[{v = domM[(mu - #) & /@ W], c}, c = M . ((Lookup[g, Key[#], 0] &) /@ v); If[c =!= 0, res[mu] = c]], {mu, cand}];
   res];
psi[k_, f_] := KeyMap[k # &, f];
basic = <|A1 -> psi[1, chi[[7]]], A2 -> psi[2, chi[[7]]], A3 -> psi[3, chi[[7]]], A4 -> psi[4, chi[[7]]], A5 -> psi[5, chi[[7]]], B1 -> chi[[1]], B2 -> psi[2, chi[[1]]], C1 -> chi[[8]]|>;
full = Association[Table[v -> fullOf[basic[v]], {v, vars}]];
chk["(A4) the full weight lists of the basic elements: psi^k(248) 248 weights, 3875 and psi^2(3875) 3875 weights, 147250 weights (with multiplicity)",
  Table[Total[full[v][[2]]], {v, vars}] === {248, 248, 248, 248, 248, 3875, 3875, 147250}];
mono = <||>;
monoVal[e_] := If[KeyExistsQ[mono, e], mono[e], Module[{v, r}, If[Total[e] == 0, r = <|zero8 -> 1|>,
      v = First[Flatten[Position[e, _?Positive]]]; r = If[Total[e] == 1 && v == 8, basic[C1], mulB[full[vars[[v]]], monoVal[e - UnitVector[8, v]]]]];
     mono[e] = r; r]];
lin[terms_] := Module[{m = Merge[Table[KeyValueMap[#1 -> t[[1]] #2 &, t[[2]]], {t, terms}] // Flatten, Total]}, Select[m, # =!= 0 &]];
uRec = Table[Module[{cr = CoefficientRules[Expand[F], vars]}, lin[Table[{c[[2]], monoVal[c[[1]]]}, {c, cr}]]], {F, Fpoly}];
Print["  recipe expansions done (", Length[mono], " monomials)", tm[]];
chk["(A4) the recipe's u_i have INTEGER orbit-sum coefficients (the divisions by 2, 6, 24, 120 are exact in Z[P]^W)", AllTrue[Flatten[Values /@ uRec], IntegerQ]];
chk["(A4) EXACT IDENTITY: the recipe's u_i (E8TrFundFormulas on the power sums of the true 248, 3875, 147250) = the Freudenthal character of V(omega_i), for i = 1..8",
  AllTrue[Range[8], KeySort[uRec[[#]]] === KeySort[chi[[#]]] &], Table[Length[uRec[[i]]] == Length[chi[[i]]], {i, 8}]];
ctrl["(A4) the recipe's u_3 is not the character of V(omega_4) (the comparison is not vacuous)", KeySort[uRec[[3]]] =!= KeySort[chi[[4]]]];
ctrl["(A4) the recipe with -31 A1 A4 in u_3 is not integral or not the character (the exact identity detects a one-coefficient change)",
  Module[{u3b = lin[Join[Table[{c[[2]], monoVal[c[[1]]]}, {c, CoefficientRules[Expand[Fpoly[[3]]], vars]}], {{-1/120, monoVal[{1, 0, 0, 1, 0, 0, 0, 0}]}}]]}, KeySort[u3b] =!= KeySort[chi[[3]]]]];
ctrl["(A4) positivity is not vacuous: the positivity predicate of (A2) is false on u_7 - u_1 (coefficient -1 at omega_1)", ! AllTrue[Values[lin[{{1, chi[[7]]}, {-1, chi[[1]]}}]], IntegerQ[#] && # > 0 &]];
(* ---------------- (A5) exponent ranges and u(xi) ---------------- *)
omegaD = Table[(Cinv . UnitVector[8, i]) . dd, {i, 8}];
qmax = Table[Max[((Cinv . #) . dd) & /@ Keys[chi[[i]]]], {i, 8}];
chk["(A5) the q-exponents of u_i along X = xi + t d fill [-<omega_i, d>, <omega_i, d>], <omega_i, d> = (68, 134, 199, 162, 123, 83, 42, 101) (max over the dominant weights; w_0 = -1)",
  omegaD === {68, 134, 199, 162, 123, 83, 42, 101} && qmax === omegaD && 2 Total[omegaD] == 1824, {omegaD, qmax}];
phi = Cyclotomic[120, x];
cycOf[expos_, mults_] := PolynomialRemainder[Total[mults x^Mod[expos, 120]], phi, x];
pxi[v_] := Module[{W = full[v][[1]], M = full[v][[2]]}, cycOf[-((Cinv . #) . marks) & /@ W, M]];
pv = Association[Table[v -> pxi[v], {v, vars}]];
uXiMine = Table[PolynomialRemainder[Together[F /. Normal[pv]], phi, x], {F, Fpoly}];
chk["(A5) u(xi) = (1, 3, 0, 3, -3, 3, -2, -2) EXACTLY in Q(zeta120) from my weight systems (<alpha_k, xi> = -2 pi i marks_k/120)", Expand[uXiMine] === {1, 3, 0, 3, -3, 3, -2, -2}, uXiMine];
ctrl["(A5) with the marks rotated (a wrong torsion point) u is not (1, 3, 0, 3, -3, 3, -2, -2)", Module[{pv2},
   pv2 = Association[Table[v -> Module[{W = full[v][[1]], M = full[v][[2]]}, cycOf[-((Cinv . #) . RotateLeft[marks]) & /@ W, M]], {v, vars}]];
   Expand[Table[PolynomialRemainder[Together[F /. Normal[pv2]], phi, x], {F, Fpoly}]] =!= {1, 3, 0, 3, -3, 3, -2, -2}]];
Put[<|"chi" -> chi, "posC" -> posC, "omegaD" -> omegaD|>, FileNameJoin[{here, "rev-ustruct-out.m"}]];
endRun[];
