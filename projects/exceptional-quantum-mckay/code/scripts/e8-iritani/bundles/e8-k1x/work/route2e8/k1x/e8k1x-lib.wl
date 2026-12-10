(* e8k1x-lib.wl : common definitions for the E8 exact Part K1 scripts (G = 2I, the binary icosahedral group, |G| = 120), over the EXACT
   field K = Q(i, sqrt5).  The port of PROJECT/work/route2e7/lr7/p2/e7k1x-lib.wl (E7, K = Q(zeta_8)) to the biquadratic field of the E8 group.
   Read by e8k1x-unit.wls, e8k1x-build.wls, e8k1x-pattern.wls, e8k1x-analyse.wls (Get by the absolute path spDir <> "/e8k1x-lib.wl", where
   spDir is the folder of the running script, found from First[$ScriptCommandLine]).  ASCII only; nothing version-specific (13.0 / 13.2.1).
   FIELD.  An element of K is stored as a polynomial in the two symbols iu (= i, iu^2 = -1) and s5 (= sqrt5, s5^2 = 5) with rational
   coefficients and degree <= 1 in each symbol, obtained by the reduction rd.  Since {1, iu, s5, iu s5} is a Q-basis of K (the minimal
   polynomials x^2 + 1 and x^2 - 5 are irreducible over Q and the extensions are linearly disjoint: sqrt5 is real, i is not), the reduced
   polynomial is a CANONICAL form: an element is zero iff its reduced form is the expression 0 (no numerical or Simplify-based zero test anywhere).
   phi = (1 + sqrt5)/2 = (1 + s5)/2.  Inverse: x^-1 = (product of the three Galois conjugates of x)/N(x), N(x) = x times that product, a
   nonzero rational for x != 0.
   K4 FORMAT (for fast sums and products of matrices): a K-matrix M = M0 + M1 iu + M2 s5 + M3 iu s5 is stored as {M0, M1, M2, M3} (rational
   matrices); products use the multiplication table of the basis (mt4 below).
   REGULAR REPRESENTATION (for fast exact ranks): multiplication by x = a + b i + c s + d is on the basis (1, i, s, is) is the rational 4 x 4
   matrix regQ[{a, b, c, d}] (columns = images); a K-matrix becomes a rational block matrix and rank_K = rank_Q / 4 (the image of the Q-linear
   map K^m -> K^n has Q-dimension 4 times its K-dimension).  MatrixRank over Q is exact.
   ROW REDUCTION.  rrefK (the canonical reduced row echelon form over K) is computed by RowReduce over Q of the realified rows (realRows4; the
   argument is in the comment above rrefKfrom4); rrefK4 (elimination in K4 form) and rrefKsym (the E7 symbolic method) are second and third
   implementations, compared with it in e8k1x-unit.wls.
   THE GROUP.  The quaternion model of 2I, mat, the closure, T_m on R_d by expansion (symPowM) and by the recursion in d in K4 form
   (symPowNext4): the last section of this file.
   PARAMETERS.  Entries of K(t) (t a parameter of a solution family) are rational functions; zero test: the numerator, as a polynomial in
   iu, s5, t over Q, reduces to 0 (canonical in Q[iu, s5, t]/(iu^2 + 1, s5^2 - 5) = K[t]).
   LOCATION.  PROJ = the project root = the parent of the nearest folder above the script that holds TCWORK-ROOT.txt (the work/ folder):
   inside a bundle, PROJ is the bundle root, which carries the project layout (scripts/data/e8, work/eki/data, ...).  *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; T0 = AbsoluteTime[];
tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
finish[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s;  MaxMemoryUsed ", Round[MaxMemoryUsed[]/10^6], " MB"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
hardFail[msg_] := (Print["FAIL  ", msg]; Print["SOME CHECKS FAILED"]; Exit[1]);
andAll[l_] := And @@ Flatten[{l}];                                    (* And over a nested list: flatten first (13.0 pitfall) *)
(* the location of the script and of the project layout *)
If[! ValueQ[spDir], spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]]];
spDir = StringReplace[spDir, "\\" -> "/"];
PROJ = Module[{d = ExpandFileName[spDir], p, n = 0, found = ""},
   While[found === "" && StringQ[d] && d =!= "" && n++ < 50, If[Global`pkgFileExistsQ[FileNameJoin[{d, "TCWORK-ROOT.txt"}]], found = d, p = Global`pkgParentDirectory[d]; d = If[p === d, "", p]]];
   If[found === "", Print["FAIL  no TCWORK-ROOT.txt in any folder above ", spDir, ": the script must lie inside the work/ tree of the project or of a bundle"]; Print["SOME CHECKS FAILED"]; Exit[1]];
   StringReplace[Global`pkgParentDirectory[found], "\\" -> "/"]];
PROJ = StringReplace[PROJ, RegularExpression["/+$"] -> ""];

(* ---------- K = Q(iu, s5) ---------- *)
rd[e_] := Expand[Expand[e] /. {Power[iu, n_Integer?(# >= 2 &)] :> (-1)^Quotient[n, 2] iu^Mod[n, 2], Power[s5, n_Integer?(# >= 2 &)] :> 5^Quotient[n, 2] s5^Mod[n, 2]}];
ratQ[c_] := MatchQ[c, _Integer | _Rational];
kElemQ[e_] := Module[{x = Expand[e]}, x === 0 || (PolynomialQ[x, {iu, s5}] && Exponent[x, iu] <= 1 && Exponent[x, s5] <= 1 && andAll[ratQ /@ Flatten[CoefficientList[x, {iu, s5}]]])];
galK[e_, {ei_, es_}] := rd[e /. {iu -> ei iu, s5 -> es s5}];       (* the Galois automorphism iu -> ei iu, s5 -> es s5 (ei, es = +-1) *)
cjK[e_] := galK[e, {-1, 1}];                                          (* complex conjugation *)
sg5K[e_] := galK[e, {1, -1}];                                         (* sqrt5 -> -sqrt5 *)
normK[x_] := rd[x galK[x, {-1, 1}] galK[x, {1, -1}] galK[x, {-1, -1}]];   (* the norm to Q *)
finv[x_] := Module[{y = rd[x], cj, nm}, If[y === 0, Print["finv: division by zero"]; Abort[]];
   cj = rd[galK[y, {-1, 1}] galK[y, {1, -1}] galK[y, {-1, -1}]]; nm = rd[y cj];
   If[! ratQ[nm] || nm == 0, Print["finv: bad norm ", nm]; Abort[]];
   rd[cj/nm]];
ztR[e_] := e === 0;                                                   (* zero test for entries that are already reduced *)
ztK[e_] := rd[e] === 0;
ztT[e_] := rd[Numerator[Together[e]]] === 0;                          (* zero test in K(t) *)
nrmT[e_] := Module[{tg = Together[e]}, rd[Numerator[tg]]/rd[Denominator[tg]]];
iK = iu; s5K = s5; phiK = (1 + s5)/2; phiInvK = (s5 - 1)/2;
(* from Mathematica algebraic numbers (I, Sqrt[5], GoldenRatio, 5^(k/2)) to the reduced form; $Failed if the number is not visibly in K *)
toK[x_] := Module[{y, tg}, y = x /. GoldenRatio -> (1 + s5)/2 /. {Complex[a_, b_] :> a + b iu} /. {Power[5, r_Rational] /; Denominator[r] == 2 :> 5^(r - 1/2) s5};
   tg = Together[y];
   If[! (PolynomialQ[Numerator[tg], {iu, s5}] && PolynomialQ[Denominator[tg], {iu, s5}] && andAll[ratQ /@ Flatten[CoefficientList[Numerator[tg], {iu, s5}]]] && andAll[ratQ /@ Flatten[CoefficientList[Denominator[tg], {iu, s5}]]]), Return[$Failed]];
   rd[rd[Numerator[tg]] finv[Denominator[tg]]]];
fromK[e_] := e /. {iu -> I, s5 -> Sqrt[5]};                           (* to Mathematica's algebraic numbers (for Solve) *)
(* into Q(zeta_120) = Q(w), w = zeta_120, reduced mod Phi_120: iu -> w^30, s5 -> the data's expression of sqrt5 (a root of x^2 - 5; the sign is
   fixed by the identification of the natural representation with the data's "2", see e8k1x-build.wls S0) *)
toW120[e_, cyc_, s5W_] := PolynomialRemainder[Expand[e /. {iu -> w^30, s5 -> s5W}], cyc, w];

(* ---------- K4 format ---------- *)
scal4[e_] := Module[{x = rd[e], ci}, ci = Coefficient[x, iu]; {x /. {iu -> 0, s5 -> 0}, ci /. s5 -> 0, Coefficient[x, s5] /. iu -> 0, Coefficient[ci, s5]}];
toK4[M_] := Module[{A = Map[scal4, M, {ArrayDepth[M]}]}, Transpose[A, RotateLeft[Range[ArrayDepth[M] + 1]]]];
fromK4[A_] := A[[1]] + iu A[[2]] + s5 A[[3]] + iu s5 A[[4]];
(* the multiplication table of the basis (1, iu, s5, iu s5): mt4[[i + 1, j + 1]] = {k, f} with e_i e_j = f e_k *)
mt4 = {{{0, 1}, {1, 1}, {2, 1}, {3, 1}}, {{1, 1}, {0, -1}, {3, 1}, {2, -1}}, {{2, 1}, {3, 1}, {0, 5}, {1, 5}}, {{3, 1}, {2, -1}, {1, 5}, {0, -5}}};
(* product of a scalar c = {c0, c1, c2, c3} with a K4 array A *)
mulS4[c_, A_] := Module[{out = ConstantArray[0 A[[1]], 4], k, f},
   Do[If[c[[i + 1]] =!= 0, Do[{k, f} = mt4[[i + 1, j + 1]]; out[[k + 1]] += f c[[i + 1]] A[[j + 1]], {j, 0, 3}]], {i, 0, 3}]; out];
(* product of two K4 matrices *)
dot4[A_, B_] := Module[{out = ConstantArray[0 (A[[1]] . B[[1]]), 4], k, f},
   Do[{k, f} = mt4[[i + 1, j + 1]]; out[[k + 1]] += f (A[[i + 1]] . B[[j + 1]]), {i, 0, 3}, {j, 0, 3}]; out];

(* ---------- the regular representation and exact ranks ---------- *)
regQ[{a_, b_, c_, d_}] := {{a, -b, 5 c, -5 d}, {b, a, 5 d, 5 c}, {c, -d, a, -b}, {d, c, b, a}};
blockQ[M_] := ArrayFlatten[Map[regQ[scal4[#]] &, M, {2}]];
rkK[M_] := If[M === {} || M[[1]] === {}, 0, Module[{r = MatrixRank[blockQ[M]]}, If[Mod[r, 4] != 0, Print["rkK: block rank ", r, " not divisible by 4"]; Abort[]]; r/4]];
(* K(t): rationalise the denominator of an entry (the norm of the denominator), then the four Q(t)-coordinates *)
ratDen[e_] := Module[{tg = Together[e], nu, de, cj}, nu = rd[Numerator[tg]]; de = rd[Denominator[tg]];
   cj = rd[galK[de, {-1, 1}] galK[de, {1, -1}] galK[de, {-1, -1}]]; {rd[nu cj], rd[de cj]}];
scal4T[e_] := Module[{x = ratDen[e]}, scal4[x[[1]]]/x[[2]]];
blockT[M_] := ArrayFlatten[Map[regQ[scal4T[#]] &, M, {2}]];
rkTblock[M_] := If[M === {} || M[[1]] === {}, 0, Module[{r = MatrixRank[blockT[M]]}, If[Mod[r, 4] != 0, Print["rkTblock: block rank ", r, " not divisible by 4"]; Abort[]]; r/4]];

(* ---------- linear algebra over K and K(t) (own row reduction, canonical forms) ---------- *)
rrefF[M_, zt_, inv_, nrm_] := Module[{A, nr, nc, r = 1, piv = {}, p},
   If[M === {} || M[[1]] === {}, Return[{{}, {}}]];
   A = Map[nrm, M, {2}]; {nr, nc} = Dimensions[A];
   Do[If[r > nr, Break[]];
    p = SelectFirst[Range[r, nr], ! zt[A[[#, c]]] &, Missing[]];
    If[! MissingQ[p],
     A[[{r, p}]] = A[[{p, r}]]; A[[r]] = Map[nrm, A[[r]] inv[A[[r, c]]]];
     Do[If[i != r && ! zt[A[[i, c]]], A[[i]] = Map[nrm, A[[i]] - A[[i, c]] A[[r]]]], {i, nr}];
     AppendTo[piv, c]; r++], {c, nc}];
   {A[[1 ;; Length[piv]]], piv}];
rrefKsym[M_] := rrefF[M, ztR, finv, rd];                              (* the E7 method on symbolic entries (slow; kept as the reference of rrefK) *)
(* rrefK: the same canonical reduced row echelon form, computed over Q.  A row w in K^n is written as the rational row of length 4n of its
   coordinates (entry-major: the 4 coordinates of w_1, then of w_2, ...).  The Q-span W_Q of {b w : b in {1, i, s, is}, w a row of M} is the
   K-row space W viewed over Q.  If w_1..w_r is the reduced echelon basis of W over K with pivots p_1 < .. < p_r, the leading slots of the
   elements of W_Q are exactly the 4r slots (p_j, k), so these are the pivots of the reduced echelon form of W_Q over Q, and its row with pivot
   (p_j, 1) is the unique element of W_Q with 1 there and 0 at the other pivot slots, i.e. w_j itself.  So RowReduce over Q (exact) gives the
   K-canonical form: keep the rows whose pivot is the first coordinate of an entry. *)
(* realRows4[A4]: A4 = {M0, M1, M2, M3} the K4 form of an m x n K-matrix; the 4m rational rows of b w (b = 1, i, s, is; w a row), entry-major.
   Multiplication by i, s, is on the coordinates (a, b, c, d): (-b, a, -d, c), (5c, 5d, a, b), (-5d, 5c, -b, a). *)
realRows4[A4_] := Module[{M0 = A4[[1]], M1 = A4[[2]], M2 = A4[[3]], M3 = A4[[4]], il},
   il[a_, b_, c_, d_] := Flatten[Transpose[{a, b, c, d}, {3, 1, 2}], {{1}, {2, 3}}];       (* rows of entry-major 4-tuples *)
   Flatten[Transpose[{il[M0, M1, M2, M3], il[-M1, M0, -M3, M2], il[5 M2, 5 M3, M0, M1], il[-5 M3, 5 M2, -M1, M0]}], 1]];
rrefKfrom4[A4_] := Module[{R, piv, keep},
   If[A4[[1]] === {} || A4[[1, 1]] === {}, Return[{{}, {}}]];
   R = DeleteCases[RowReduce[realRows4[A4]], {0 ..}];
   If[R === {}, Return[{{}, {}}]];
   piv = Table[First[FirstPosition[r, x_ /; x =!= 0, {0}, {1}, Heads -> False]], {r, R}];
   keep = Flatten[Position[piv, p_ /; Mod[p - 1, 4] == 0]];
   If[4 Length[keep] != Length[R], Print["rrefK: ", Length[R], " Q-pivots, not 4 x ", Length[keep]]; Abort[]];
   {Table[Map[#[[1]] + iu #[[2]] + s5 #[[3]] + iu s5 #[[4]] &, Partition[R[[j]], 4]], {j, keep}], Quotient[piv[[keep]] - 1, 4] + 1}];
rrefK[M_] := If[M === {} || M[[1]] === {}, {{}, {}}, rrefKfrom4[toK4[M]]];
(* the K-rank from the realified rows (4 x the K-rank) *)
rkKfrom4[A4_] := If[A4[[1]] === {} || A4[[1, 1]] === {}, 0, Module[{r = MatrixRank[realRows4[A4]]}, If[Mod[r, 4] != 0, Print["rkKfrom4: rank ", r, " not divisible by 4"]; Abort[]]; r/4]];
(* rrefK4: the same by elimination in K4 form (each row = 4 rational vectors; a second implementation, compared in the unit tests) *)
rrefK4[M_] := Module[{A, nr, nc, r = 1, piv = {}, p, s, z4},
   If[M === {} || M[[1]] === {}, Return[{{}, {}}]];
   {nr, nc} = Dimensions[M];
   z4[v_] := v[[1]] === 0 && v[[2]] === 0 && v[[3]] === 0 && v[[4]] === 0;
   A = Table[Transpose[scal4 /@ M[[i]]], {i, nr}];
   Do[If[r > nr, Break[]];
    p = SelectFirst[Range[r, nr], ! z4[A[[#, All, c]]] &, Missing[]];
    If[! MissingQ[p],
     A[[{r, p}]] = A[[{p, r}]];
     A[[r]] = mulS4[scal4[finv[fromK4[A[[r, All, c]]]]], A[[r]]];
     Do[If[i != r, s = A[[i, All, c]]; If[! z4[s], A[[i]] = A[[i]] - mulS4[s, A[[r]]]]], {i, nr}];
     AppendTo[piv, c]; r++], {c, nc}];
   {Table[Map[rd, fromK4[A[[i]]]], {i, Length[piv]}], piv}];
rrefT[M_] := rrefF[M, ztT, 1/# &, nrmT];
rkKrref[M_] := If[M === {} || M[[1]] === {}, 0, Length[rrefKsym[M][[2]]]];  (* the rank by the symbolic row reduction (the E7 method; rkK is the block rank) *)
rkT[M_] := If[M === {} || M[[1]] === {}, 0, Length[rrefT[M][[2]]]];
nullK[M_] := Module[{R, piv, nc, free}, If[M === {}, Return[{}]]; {R, piv} = rrefK[M]; nc = Length[M[[1]]]; free = Complement[Range[nc], piv];
   Table[Module[{v = ConstantArray[0, nc]}, v[[f]] = 1; Do[v[[piv[[i]]]] = rd[-R[[i, f]]], {i, Length[piv]}]; v], {f, free}]];
(* trace of T (columns = images, monomial coordinates) on the T-stable row space W *)
trOn[W_, T_] := Module[{R, piv}, If[W === {}, Return[0]]; {R, piv} = rrefK[W]; If[piv === {}, 0, rd[Tr[rd[(R . Transpose[T])[[All, piv]]]]]]];

(* incremental echelon basis {rows, pivots} (each row 1 at its pivot and 0 at the pivots of the earlier rows): reduce v by the rows in order;
   returns {new basis, True} if v was independent (and adds it), {basis, False} otherwise *)
echAdd[{rows_, pivs_}, v_, zt_, nrm_, inv_] := Module[{x = Map[nrm, v], p},
   Do[If[! zt[x[[pivs[[i]]]]], x = Map[nrm, x - x[[pivs[[i]]]] rows[[i]]]], {i, Length[rows]}];
   p = SelectFirst[Range[Length[x]], ! zt[x[[#]]] &, 0];
   If[p == 0, {{rows, pivs}, False}, x = Map[nrm, x inv[x[[p]]]]; {{Append[rows, x], Append[pivs, p]}, True}]];

(* ---------- polynomials in t over K: remainder, gcd, the degree of a map P^1 -> P^N ---------- *)
polyRemK[a_, b_, t_] := Module[{r = rd[a], db = Exponent[b, t], lb = finv[Coefficient[b, t, Exponent[b, t]]], dr},
   While[r =!= 0 && (dr = Exponent[r, t]) >= db, r = rd[r - Coefficient[r, t, dr] lb t^(dr - db) b]]; r];
gcdK[a_, b_, t_] := Module[{x = rd[a], y = rd[b], r}, While[y =!= 0, r = polyRemK[x, y, t]; x = y; y = r];
   If[x === 0, 0, rd[x finv[Coefficient[x, t, Exponent[x, t]]]]]];
gcdListK[l_, t_] := Fold[gcdK[#1, #2, t] &, 0, l];
(* the degree of the map P^1 -> P^N, t -> [P_0(t) : ... : P_N(t)], P_j in K[t] not all zero: max deg P_j - deg gcd *)
mapDegK[l_, t_] := Module[{nz = DeleteCases[rd /@ l, 0], g}, If[nz === {}, Return[$Failed]]; g = gcdListK[nz, t];
   Max[Exponent[#, t] & /@ nz] - Exponent[g, t]];

(* ---------- K(t): conversion of Mathematica's algebraic numbers inside rational functions of free parameters ---------- *)
toKT[x_] := Module[{y, tg}, y = x /. GoldenRatio -> (1 + s5)/2 /. {Complex[a_, b_] :> a + b iu} /. {Power[5, r_Rational] /; Denominator[r] == 2 :> 5^(r - 1/2) s5};
   tg = Together[y]; If[! FreeQ[tg, Power[_?NumberQ, _Rational] | Complex | Root | AlgebraicNumber | I | GoldenRatio], Return[$Failed]]; nrmT[tg]];

(* ---------- the group 2I over K ----------
   Quaternions q = a + b i + c j + d k as {a, b, c, d}, a..d in Q(sqrt5) (reduced elements of K); mat q = {{a + i b, c + i d}, {-c + i d, a - i b}}
   (an algebra homomorphism H -> M_2(K), unit quaternions -> SU(2)); 2I = <i, (1+i+j+k)/2, (phi + phi^-1 i + j)/2> (the generators of
   eklg-clustersp.wls S0).  R = K[x, y] with the DIRECT action T_m x = m11 x + m21 y, T_m y = m12 x + m22 y (so R_1 = V = mat, columns = images);
   T_(m m') = T_m T_m' on every R_d. *)
qmul[{a1_, b1_, c1_, d1_}, {a2_, b2_, c2_, d2_}] := rd /@ {a1 a2 - b1 b2 - c1 c2 - d1 d2, a1 b2 + b1 a2 + c1 d2 - d1 c2, a1 c2 - b1 d2 + c1 a2 + d1 b2, a1 d2 + b1 c2 - c1 b2 + d1 a2};
qconj[{a_, b_, c_, d_}] := rd /@ {a, -b, -c, -d};
mat[{a_, b_, c_, d_}] := Map[rd, {{a + iu b, c + iu d}, {-c + iu d, a - iu b}}, {2}];
e0 = {1, 0, 0, 0}; qi = {0, 1, 0, 0}; c6 = {1, 1, 1, 1}/2; c8 = rd /@ ({phiK, phiInvK, 1, 0}/2);
gens2I = {qi, c6, c8};
closure[gs_] := Module[{els = {e0}, queue = {e0}, seen = <|e0 -> True|>, h, gnew}, While[queue =!= {}, h = First[queue]; queue = Rest[queue];
    Do[gnew = qmul[h, s]; If[! KeyExistsQ[seen, gnew], seen[gnew] = True; AppendTo[els, gnew]; AppendTo[queue, gnew]], {s, gs}]]; els];
(* T_m on R_d for a 2 x 2 matrix m over K, by expansion (reference) *)
symPowM[d_, m_] := Transpose[Table[PadRight[CoefficientList[rd[(m[[1, 1]] + m[[2, 1]] yy)^(d - i) (m[[1, 2]] + m[[2, 2]] yy)^i], yy], d + 1], {i, 0, d}]];
(* the same by the recursion in d, in K4 form: column i < d of T_m|R_d is (m11 x + m21 y) times column i of T_m|R_(d-1), column d is
   (m12 x + m22 y) times column d-1; m4 = {scal4[m11], scal4[m12], scal4[m21], scal4[m22]} *)
symPowNext4[S4_, {a4_, b4_, c4_, e4_}] := Module[{X, Y, first, last},
   X = Map[Append[#, ConstantArray[0, Length[#[[1]]]]] &, S4]; Y = Map[Prepend[#, ConstantArray[0, Length[#[[1]]]]] &, S4];
   first = mulS4[a4, X] + mulS4[c4, Y]; last = mulS4[b4, X[[All, All, -1]]] + mulS4[e4, Y[[All, All, -1]]];
   Table[Join[first[[k]], Transpose[{last[[k]]}], 2], {k, 4}]];
mat4[m_] := {scal4[m[[1, 1]]], scal4[m[[1, 2]]], scal4[m[[2, 1]]], scal4[m[[2, 2]]]};
S4one = {{{1}}, {{0}}, {{0}}, {{0}}};                                 (* T_m on R_0 *)
