(* [work] location block inserted by the archive builder (4 Oct 2026; see work/README.md): Global`TCWork = the nearest folder above this file that holds TCWORK-ROOT.txt (the work/ folder), Global`TCProj = its parent (the project folder), found from $InputFileName (file read by Get) or else from the first element of $ScriptCommandLine (wolframscript -file, tc-launch.wls); the laptop paths of the original are written as Global`TCWork <> "..." and Global`TCProj <> "..." (work/REWRITES.tsv).  NON-FATAL variant (fix pass, 4 Oct 2026), used because this file locates its own folder: outside a work/ tree both are set to the non-existent folder /TCWORK-ROOT-NOT-FOUND (a NOTE goes to stderr) and the file continues, as the original did on a machine without the laptop paths. *)
Module[{tcC, tcF, tcR = "", tcD, tcP, tcN}, tcC = Select[{If[StringQ[$InputFileName], $InputFileName, ""], If[ListQ[$ScriptCommandLine] && Length[$ScriptCommandLine] > 0 && StringQ[First[$ScriptCommandLine]], First[$ScriptCommandLine], ""]}, # =!= "" &]; Do[tcD = DirectoryName[ExpandFileName[tcF]]; tcN = 0; While[tcR === "" && StringQ[tcD] && tcD =!= "" && tcN++ < 200, If[FileExistsQ[FileNameJoin[{tcD, "TCWORK-ROOT.txt"}]], tcR = tcD, tcP = ParentDirectory[tcD]; tcD = If[tcP === tcD, "", tcP]]]; If[tcR =!= "", Break[]], {tcF, tcC}]; Which[tcR =!= "", Global`TCWork = StringReplace[StringReplace[tcR, "\\" -> "/"], RegularExpression["/+$"] -> ""]; Global`TCProj = StringReplace[ParentDirectory[Global`TCWork], "\\" -> "/"], StringQ[Global`TCWork] && FileExistsQ[FileNameJoin[{Global`TCWork, "TCWORK-ROOT.txt"}]], Null, True, Global`TCWork = "/TCWORK-ROOT-NOT-FOUND/work"; Global`TCProj = "/TCWORK-ROOT-NOT-FOUND"; WriteString["stderr", "NOTE  [work] no TCWORK-ROOT.txt in any folder above " <> ToString[tcC] <> ": this file locates its own folder and runs outside the archived work/ tree; its former laptop paths (Global`TCWork, Global`TCProj) point to the non-existent folder /TCWORK-ROOT-NOT-FOUND\n"]]];
(* eklg-clustersp.wls : Part K1 for type E_T (T = 6, 7, 8) over a prime field F_p -- the C^x-fixed G-clusters of Z = G-Hilb(C^2), the
   tautological bundles and the McKay matrix, by the method of e6lg-clusters.wls (matrix units, quotient patterns, Schubert charts), with all
   linear algebra and the chart equations over F_p, p = 1 mod 240 (so that F_p contains the 120th roots of unity: i, sqrt2, sqrt3, sqrt5 are the
   images of their expressions in w = zeta_N of the group data under w -> r, r a primitive N-th root of unity mod p; the character table of the
   group data is then the character table mod p of the representations built here).  The clusters are defined over a number field and the
   statements used (ranks, the solution sets of the chart equations, the Hilbert functions, the Pluecker degrees) specialise to F_p for all but
   finitely many p; T = 6 is the regression test against the exact computation of e6lg-clusters.wls over Q(i, sqrt3).
   Patterns: EXHAUSTIVE for T = 6, 7; for T = 8 (argument "predicted") only the patterns predicted by the candidate McKay matrix (eklg-mkformula.wls)
   at the np isolated fixed points and on C: completeness then follows from the fixed-point count (the fixed locus of Z is np points and the curve C,
   eklg-frame.wls; distinct homogeneous clusters are distinct fixed points).
   Output: the fixed-point data of R_rho, [R_rho] by localisation, compared with the candidate EXACTLY; the McKay isometry.
   Arguments: T [p] [mode: "all" (default for 6, 7) or "predicted" (default for 8)].  Writes eki/data/e<T>lg-clustersp.m.  PASS/FAIL, exit 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
dataDir = spDir <> "/data";
args = Rest[$ScriptCommandLine]; TT = If[Length[args] >= 1, ToExpression[args[[1]]], 7];
pp = If[Length[args] >= 2 && StringTrim[args[[2]]] =!= "", ToExpression[args[[2]]], Module[{k = 4200}, While[! PrimeQ[1 + 240 k], k++]; 1 + 240 k]];
mode = If[Length[args] >= 3, StringTrim[args[[3]]], If[TT == 8, "predicted", "all"]];
gd = Get[(Global`TCProj <> "/scripts/data/e") <> ToString[TT] <> "/e" <> ToString[TT] <> "-group-data.m"];
{irrNames, clSize, dims, chiW, nodeChar, Cart, cyc} = {"irrNames", "clSize", "dims", "chi", "nodeChar", "Cart", "cyclotomic"} /. gd;
fr = Get[dataDir <> "/e" <> ToString[TT] <> "lg-frame.m"]; {kAt, kC, chiZ, chiX, Nw, ptNames, wts} = {"kAt", "kC", "chiZ", "chiX", "Nw", "ptNames", "wts"} /. fr;
fx = Get[dataDir <> "/e" <> ToString[TT] <> "lg-fix.m"]; pts = "pts" /. fx; cN = "cN" /. fx;
MKcand = "MK" /. Get[dataDir <> "/e" <> ToString[TT] <> "lg-mkformula.m"];
ncl = Length[dims]; rk = ncl - 1; nG = Total[dims^2]; np = Length[pts];
Print["eklg-clustersp.wls   ", DateString[], "   type E", TT, ", |G| = ", nG, ", p = ", pp, ", mode ", mode];
chk["p is prime and p = 1 mod 240", PrimeQ[pp] && Mod[pp, 240] == 1];
(* ---------- F_p and the images of the constants ---------- *)
rr = PowerMod[PrimitiveRoot[pp], (pp - 1)/Nw, pp];
chk["r is a primitive N-th root of unity mod p and a root of the cyclotomic polynomial of the group data", MultiplicativeOrder[rr, pp] == Nw && Mod[cyc /. w -> rr, pp] == 0];
wP[e_] := Mod[e /. w -> rr, pp];
iP = Mod[rr^(Nw/4), pp]; s2P = Mod[rr^(Nw/8) + PowerMod[rr, -Nw/8, pp], pp]; s3P = Mod[rr^(Nw/12) + PowerMod[rr, -Nw/12, pp], pp];
s5P = If[Mod[Nw, 5] == 0, Mod[1 + 2 (rr^(Nw/5) + PowerMod[rr, -Nw/5, pp]), pp], 0];
chk["the images satisfy i^2 = -1, sqrt2^2 = 2, sqrt3^2 = 3 (and sqrt5^2 = 5 for T = 8) mod p", Mod[iP^2 + 1, pp] == 0 && Mod[s2P^2 - 2, pp] == 0 && Mod[s3P^2 - 3, pp] == 0 && (TT != 8 || Mod[s5P^2 - 5, pp] == 0)];
sqP[2] = s2P; sqP[3] = s3P; sqP[5] = s5P;
toP[x_] := Module[{y = x /. Complex[a_, b_] :> a + b iP}, y = y /. Power[n_Integer, e_Rational] /; Denominator[e] == 2 :> sqP[n]^(2 e); y = Together[y];
   If[! NumberQ[y], Print["toP: not a number: ", x]; Abort[]]; Mod[Numerator[y] PowerMod[Denominator[y], -1, pp], pp]];
toPm[m_] := Map[toP, m, {-1}];
invP[x_] := PowerMod[x, -1, pp];
rkP[M_] := If[M === {} || M[[1]] === {}, 0, MatrixRank[M, Modulus -> pp]];
rrefP[M_] := If[M === {} || M[[1]] === {}, {}, DeleteCases[RowReduce[M, Modulus -> pp], {0 ..}]];
nullP[M_] := If[M === {}, {}, NullSpace[M, Modulus -> pp]];

(* ============================== S0  the group, exactly, and its representations ============================== *)
section["S0  the binary polyhedral group as quaternions, its classes and its irreducible representations (exact), then mod p"];
qmul[{a1_, b1_, c1_, d1_}, {a2_, b2_, c2_, d2_}] := Expand[{a1 a2 - b1 b2 - c1 c2 - d1 d2, a1 b2 + b1 a2 + c1 d2 - d1 c2, a1 c2 - b1 d2 + c1 a2 + d1 b2, a1 d2 + b1 c2 - c1 b2 + d1 a2}];
qconj[{a_, b_, c_, d_}] := {a, -b, -c, -d};
mat[{a_, b_, c_, d_}] := {{a + I b, c + I d}, {-c + I d, a - I b}};
e0 = {1, 0, 0, 0}; qi = {0, 1, 0, 0}; c6 = {1, 1, 1, 1}/2;
closure[gens_] := FixedPoint[Union[#, Flatten[Table[qmul[a, b], {a, #}, {b, #}], 1]] &, Union[gens, {e0}]];
phiG = (1 + Sqrt[5])/2;
gens = Switch[TT, 6, {qi, c6}, 7, {qi, c6, {1, 1, 0, 0}/Sqrt[2]}, 8, {qi, c6, Expand[{phiG, (Sqrt[5] - 1)/2, 1, 0}/2]}];
GG = closure[gens]; nGG = Length[GG];
chk["the group generated has |G| = " <> ToString[nG] <> " elements", nGG == nG];
gi = Association[Table[GG[[j]] -> j, {j, nGG}]];
ord[g_] := Module[{k = 1, h = g}, While[h =!= e0, h = qmul[h, g]; k++]; k];
conjCl[g_] := Union[Table[qmul[x, qmul[g, qconj[x]]], {x, GG}]];
cls = DeleteDuplicates[conjCl /@ GG];
chk["the number of conjugacy classes is rank + 1", Length[cls] == ncl];
T2 = closure[{qi, c6}];
(* the matrices of the irreducible representations, exactly *)
Tm[d_, g_] := Module[{m = mat[g]}, Transpose[Table[PadRight[CoefficientList[Expand[(m[[1, 1]] + m[[2, 1]] yy)^(d - i) (m[[1, 2]] + m[[2, 2]] yy)^i], yy], d + 1], {i, 0, d}]]];
kIdx[g_] := Module[{Q8 = Select[T2, Count[#, 0] == 3 &], c3 = qmul[c6, c6]}, Which[MemberQ[Q8, g], 0, MemberQ[Q8, qmul[qconj[c3], g]], 1, True, 2]];
om = (-1 + I Sqrt[3])/2; omPow[k_] := {1, om, Expand[om^2]}[[Mod[k, 3] + 1]];
rotAbs[g_] := Table[Abs[Expand[qmul[g, qmul[UnitVector[4, j + 1], qconj[g]]]][[i + 1]]], {i, 3}, {j, 3}];   (* the permutation of the axes (octahedral) *)
s3std[g_] := Module[{P = rotAbs[g], b1 = {1, -1, 0}, b2 = {0, 1, -1}, co}, co[v_] := {v[[1]], -v[[3]]}; Transpose[{co[P . b1], co[P . b2]}]];
galois5[m_] := m /. Sqrt[5] -> -Sqrt[5];
irrMats = Switch[TT,
   6, {Function[g, {{1}}], Function[g, {{omPow[kIdx[g]]}}], Function[g, {{omPow[-kIdx[g]]}}], Function[g, mat[g]], Function[g, omPow[kIdx[g]] mat[g]], Function[g, omPow[-kIdx[g]] mat[g]], Function[g, Tm[2, g]]},
   7, Module[{sg}, sg[g_] := If[MemberQ[T2, g], 1, -1];
     {Function[g, {{1}}], Function[g, {{sg[g]}}], Function[g, mat[g]], Function[g, sg[g] mat[g]], Function[g, s3std[g]], Function[g, Tm[2, g]], Function[g, sg[g] Tm[2, g]], Function[g, KroneckerProduct[mat[g], s3std[g]]]}],
   8, {Function[g, {{1}}], Function[g, mat[g]], Function[g, galois5[mat[g]]], Function[g, Tm[2, g]], Function[g, galois5[Tm[2, g]]], Function[g, KroneckerProduct[mat[g], galois5[mat[g]]]],
     Function[g, Tm[3, g]], Function[g, Tm[4, g]], Function[g, Tm[5, g]]}];
(* identify with the group-data labels: class values numerically *)
repsC = First /@ cls;
chiMine = Table[N[Tr[irrMats[[a]][g]], 30], {a, ncl}, {g, repsC}];
chiDataC = N[chiW /. w -> Exp[2 Pi I/Nw], 30];
(* match classes: column j of the data table <-> my class via the V-character and the order, then irreps by rows *)
Vdata = First[First[Position[irrNames, "2"]]];
vMine = Table[N[2 g[[1]], 30], {g, repsC}];
classPerm = Table[Module[{c = Select[Range[ncl], Abs[vMine[[#]] - chiDataC[[Vdata, j]]] < 10^-20 && Length[cls[[#]]] == clSize[[j]] &]}, c], {j, ncl}];
(* resolve ties by the full rows of the characters *)
Module[{cands = Tuples[classPerm], okp},
  okp = Select[cands, DuplicateFreeQ[#] && Module[{t = chiMine[[All, #]]}, Sort[Round[t, 10^-15]] === Sort[Round[chiDataC, 10^-15]]] &];
  classOrder = If[okp === {}, $Failed, First[okp]]];
chk["the classes of the constructed group match the group-data classes (V-character, class size, character rows)", classOrder =!= $Failed];
irrMap = Table[First[Select[Range[ncl], Max[Abs[chiMine[[#, classOrder]] - chiDataC[[a]]]] < 10^-20 &], Missing[]], {a, ncl}];
chk["every data irrep is realised by exactly one constructed representation (the characters agree)", FreeQ[irrMap, Missing] && DuplicateFreeQ[irrMap]];
irrOfData = irrMats[[irrMap]];                                                       (* irrOfData[[a]] realises irrNames[[a]] *)
chk["each constructed representation is a homomorphism (30 random pairs each)", SeedRandom[240]; And @@ Flatten[Table[Module[{g = RandomChoice[GG], h = RandomChoice[GG]},
      Expand[irrOfData[[a]][qmul[g, h]] - irrOfData[[a]][g] . irrOfData[[a]][h]] === 0 irrOfData[[a]][g]], {a, ncl}, {30}]]];

(* ============================== S1  mod p: R_d, the invariants, R/n ============================== *)
section["S1  the action on R_d mod p, the invariants and the degree bound"];
Dmax = Switch[TT, 6, 12, 7, 18, 8, 30];
matP = Association[Table[g -> toPm[mat[g]], {g, GG}]];
TmP[d_, g_] := Module[{m = matP[g]}, Transpose[Table[Mod[PadRight[CoefficientList[Expand[(m[[1, 1]] + m[[2, 1]] yy)^(d - i) (m[[1, 2]] + m[[2, 2]] yy)^i], yy], d + 1], pp], {i, 0, d}]]];
TT0 = Table[Table[TmP[d, g], {g, GG}], {d, 0, Dmax}];
Print["  R_d mod p built for d <= ", Dmax, tm[]];
invSpaceP[d_] := rrefP[Transpose[Mod[Total[TT0[[d + 1]]] invP[nG], pp]]];
invDegs = Select[Range[1, Dmax], invSpaceP[#] =!= {} &];
Print["  degrees <= ", Dmax, " carrying invariants: ", invDegs];
xMat[d_] := Table[If[r == c, 1, 0], {r, d + 2}, {c, d + 1}]; yMat[d_] := Table[If[r == c + 1, 1, 0], {r, d + 2}, {c, d + 1}];
r1Times[d_, B_] := If[B === {}, {}, Mod[Join[B . Transpose[xMat[d]], B . Transpose[yMat[d]]], pp]];
nRows[d_] := Module[{rows = {}}, Do[If[e >= 1 && invSpaceP[e] =!= {}, Module[{B = invSpaceP[e]}, Do[B = r1Times[f, B], {f, e, d - 1}]; rows = Join[rows, B]]], {e, 1, d}]; rows];
hilbN = Table[d + 1 - rkP[nRows[d]], {d, 0, Dmax}];
Print["  Hilbert function of R/n: ", hilbN];
chk["R/n vanishes in degree " <> ToString[Dmax] <> " (every cluster lives in degrees < " <> ToString[Dmax] <> ")", Last[hilbN] == 0];

(* ============================== S2  matrix units and transfer data ============================== *)
section["S2  multiplicities, matrix units E_ij mod p, weight-1 spaces, multiplication transfer"];
irrP = Table[Association[Table[g -> toPm[irrOfData[[a]][g]], {g, GG}]], {a, ncl}];
msD = Table[Module[{}, Mod[Sum[toP[Tr[irrOfData[[a]][qconj[g]]]] Tr[TT0[[d + 1, gi[g]]]], {g, GG}] invP[nG], pp]], {d, 0, Dmax}, {a, ncl}];
chk["the multiplicities sum correctly: sum_a dim_a ms(d, a) = d + 1 (as integers < p)", And @@ Table[dims . msD[[d + 1]] == d + 1, {d, 0, Dmax}]];
Eunit[d_, a_, i_, j_] := Mod[dims[[a]] invP[nG] Sum[irrP[[a]][qconj[g]][[j, i]] TT0[[d + 1, gi[g]]], {g, GG}], pp];
E11 = Table[Eunit[d, a, 1, 1], {d, 0, Dmax}, {a, ncl}];
UU = Table[rrefP[Transpose[E11[[d + 1, a]]]], {d, 0, Dmax}, {a, ncl}];
chk["dim U_a(R_d) = ms(d, a) for all d, a", And @@ Flatten[Table[Length[UU[[d + 1, a]]] == msD[[d + 1, a]], {d, 0, Dmax}, {a, ncl}]]];
Print["DIAG"];
bad = Select[Flatten[Table[{d, a, Length[UU[[d + 1, a]]], msD[[d + 1, a]]}, {d, 0, Dmax}, {a, ncl}], 1], #[[3]] != #[[4]] &];
Print["  mismatches {d, a, dim U, ms}: ", bad];
Do[Module[{d = b[[1]], a = b[[2]], M = E11[[b[[1]] + 1, b[[2]]]]}, Print["    d = ", d, ", ", irrNames[[a]], ": rank of E11 ", rkP[M], ", dims of E11 ", Dimensions[M], ", UU entry ", Short[UU[[d + 1, a]], 3]]], {b, Take[bad, UpTo[4]]}];
