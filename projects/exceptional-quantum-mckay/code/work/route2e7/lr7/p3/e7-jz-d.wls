(* e7-jz-d.wls -- agent p3 (E7 large radius, workflow 1), 6 Oct 2026.  NUMERICAL CONFIRMATION (not an input of any proof):
   the normalisation of J^Z against the columns of A^{-1}_pred, and a preview of A^{-1} = A^{-1}_pred, at h1 = -1/50 - i.
   The eight ray periods Pi_k(t) of the Stanage thimble run (work/route2e7/thim7/data/thim7-cluster.m, "Pi": rays {k, m} -> t -> value,
   t = 1/4, ..., 3, h1 = -1/50 - i) are compared with  sum_e (A^{-1}_pred)_{ke}(h1) J^Z_e(X(t)),  where A^{-1}_pred is the closed form of
   work/eki/data/e7lg-k2.m and J^Z_e(X(t)) = J_e (1 + delta_e) (points, 1_C), J_omega (1 + delta_C) + J_1C delta'_C (omega_C), with the
   leading terms J_e of e7-jz-a and the path series delta_e(t) = sum_{n <= nTop} c_{e,n} e^{-n t} of the one-variable recursion (e7-jz-c C1).
   Pre-registered (before the first run): for t in {1/2, 3/4, 1, 5/4, 3/2, 2, 3} and all eight rays the relative deviation is <= 1e-25;
   controls that must FAIL that test: (c1) the columns E2&E1 and E4&E5 exchanged (same weights, same Gamma factor); (c2) J_omega with +x_3;
   (c3) the leading terms only (no instanton corrections), at t = 3; (c4) the point columns without the factor z.
   Arguments: [nTop] (default 260), [prec] (default 150).  PASS/FAIL, exit 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 2}]] <> "e" <> ToString[ex]]]];
myDir = DirectoryName[First[$ScriptCommandLine]];
PROJ = "G:/My Drive/Projects/TypeECRC";
args = Rest[$ScriptCommandLine]; nTop = If[Length[args] >= 1, ToExpression[args[[1]]], 260]; prec = If[Length[args] >= 2, ToExpression[args[[2]]], 150];
Print["e7-jz-d.wls   ", DateString[], "   nTop = ", nTop, ", precision ", prec];
gd = Get[PROJ <> "/scripts/data/e7/e7-group-data.m"]; {Cart, marks} = {"Cart", "marks"} /. gd;
k2 = Get[PROJ <> "/work/eki/data/e7lg-k2.m"];
th = Get[PROJ <> "/work/route2e7/thim7/data/thim7-cluster.m"];
dA = Get[FileNameJoin[{myDir, "data", "e7-jz-a.m"}]];
rk = 7; nG = 48; dd = {1, 1, 1, 2, 3, 4, 5}; Cinv = Inverse[Cart];
posR = dA["posRoots"]; Dyn = dA["Dynkin"]; JleadPath = dA["JleadPath"];
h1 = -1/50 - I;
rays = "rays" /. k2; AC = "AinvClosed" /. k2;
PiD = th["Pi"];
chk["the thim7 cluster data hold the eight rays of e7lg-k2.m (same {k, m} keys)", Sort[Keys[PiD]] === Sort[rays]];
tList = {1/4, 1/2, 3/4, 1, 5/4, 3/2, 2, 3};
chk["every ray has a period at every t in {1/4, ..., 3}", AllTrue[rays, Function[r, AllTrue[tList, KeyExistsQ[PiD[r], #] &]]]];

(* the path series at h1 *)
Kab[a_, b_, g_] := (Cart . g)[[a]] (Cart . g)[[b]];
Cm0 = Table[Module[{m = ConstantArray[0, {8, 8}]}, Do[m[[1, c + 1]] = KroneckerDelta[a, c], {c, rk}];
     Do[m[[b + 1, 1]] = -nG Cart[[a, b]]; Do[m[[b + 1, c + 1]] = Sum[Kab[a, b, g] g[[c]], {g, posR}], {c, rk}], {b, rk}]; m], {a, rk}];
Kd0 = Sum[dd[[j]] Sum[Cinv[[j, a]] Cm0[[a]], {a, rk}], {j, rk}];
Gm[g_] := Module[{m = ConstantArray[0, {8, 8}]}, Do[m[[b + 1, c + 1]] = (Cart . g)[[b]] g[[c]], {b, rk}, {c, rk}]; m];
GmL = Gm /@ posR; gdl = (# . dd) & /@ posR; gml = (# . marks) & /@ posR;
hv = SetPrecision[h1, prec];
Kdm = Table[Sum[If[Mod[m, gdl[[i]]] == 0, 2 gdl[[i]] SetPrecision[Exp[2 Pi I (m/gdl[[i]]) gml[[i]]/48], prec] GmL[[i]], 0], {i, 63}], {m, nTop}];
M0 = N[(hv/2) (KroneckerProduct[Kd0, IdentityMatrix[8]] - KroneckerProduct[IdentityMatrix[8], Transpose[Kd0]]), prec];
P = Table[0, {nTop}]; P0 = IdentityMatrix[8];
Do[Module[{rhs = (hv/2) (Kdm[[n]] . P0 + Sum[Kdm[[m]] . P[[n - m]], {m, 1, n - 1}])}, P[[n]] = Partition[LinearSolve[-n IdentityMatrix[64] - M0, Flatten[rhs]], 8]], {n, nTop}];
colVec = Join[Table[Prepend[Dyn[[e]], 1], {e, 7}]]; omVec = Prepend[-Cart[[3]], 0];
cs = Table[Join[Table[P[[n]][[1]] . colVec[[e]], {e, 7}], {P[[n]][[1]] . omVec}], {n, nTop}];   (* columns 1..7: delta's; 8: delta'_C *)
Print["  path series computed to n = ", nTop, tm[], ";  |c_{e,n}|^{1/n} at n = nTop: ", NumberForm[N[Max[Abs[cs[[nTop]]]]^(1/nTop)], 4]];
deltas[t_] := Table[Sum[cs[[n, e]] Exp[-n t], {n, nTop}], {e, 8}];
tailEst[t_] := Max[Abs[cs[[nTop]]]] Exp[-nTop t];
JL[t_] := N[JleadPath /. {hh -> hv, tt -> t}, prec];
JZof[t_, opt_] := Module[{jl = JL[t], dl = deltas[t], jz},
   If[opt === "zfree", jl = ReplacePart[jl, Table[e -> jl[[e]]/(2/hv), {e, 6}]]];
   If[opt === "omegaPlus", jl = ReplacePart[jl, 8 -> -jl[[8]]]];
   jz = Join[Table[jl[[e]] (1 + dl[[e]]), {e, 7}], {jl[[8]] (1 + dl[[7]]) + jl[[7]] dl[[8]]}];
   If[opt === "leading", jz = jl];
   If[opt === "swap13", jz = jz[[{3, 2, 1, 4, 5, 6, 7, 8}]]];
   jz];
Ainv = N[AC /. {hh -> hv, zz -> 2/hv, q -> Exp[I Pi hv]}, prec];
devOf[opt_, t_] := Max[Table[Module[{pi = SetPrecision[PiD[rays[[k]]][t], prec], pred = Ainv[[k]] . JZof[t, opt]}, Abs[pi - pred]/Abs[pi]], {k, 8}]];

section["the comparison Pi_k(t) = sum_e (A^{-1}_pred)_{ke} J^Z_e(X(t)) at h1 = -1/50 - i"];
res = Table[{t, devOf["full", t], devOf["leading", t], tailEst[t]}, {t, tList}];
Do[Print["  t = ", r[[1]], ":  max over the 8 rays of |Pi - A^{-1}_pred J^Z|/|Pi| = ", e2[r[[2]]], ";  with the leading terms J_e only: ", e2[r[[3]]],
   ";  series tail estimate |c_nTop| e^{-nTop t} = ", e2[r[[4]]]], {r, res}];
Print["  sizes at t = 3: |Pi_k| = ", e2 /@ Table[PiD[r][3], {r, rays}], ";  max |(A^{-1}_pred)_{ke} J^Z_e| = ", e2[Max[Abs[Flatten[Table[Ainv[[k]] JZof[3, "full"], {k, 8}]]]]]];
chk["NUMERICAL: for t in {1/2, 3/4, 1, 5/4, 3/2, 2, 3} and all eight rays, Pi_k(t) = sum_e (A^{-1}_pred)_{ke} J^Z_e(X(t)) to 1e-25 relative (J^Z with the instanton series)",
  AllTrue[Select[res, #[[1]] >= 1/2 &], #[[2]] <= 10^-25 &]];
Print["  (t = 1/4: deviation ", e2[res[[1, 2]]], ", tail estimate ", e2[res[[1, 4]]], "; informative only, the series converges slowly there)"];
ctrl["(c3) the leading terms alone fail the 1e-25 test at t = 3 (the instanton corrections are needed)", devOf["leading", 3] > 10^-25];
ctrl["(c1) with the columns E2&E1 and E4&E5 of J^Z exchanged the test fails at t = 3", devOf["swap13", 3] > 10^-25];
ctrl["(c2) with J_omega = +x_3 kappa_C (opposite sign) the test fails at t = 3", devOf["omegaPlus", 3] > 10^-25];
ctrl["(c4) with the point columns without the factor z the test fails at t = 3", devOf["zfree", 3] > 10^-25];
Print["  control deviations at t = 3: leading only ", e2[devOf["leading", 3]], ", swap ", e2[devOf["swap13", 3]], ", omega sign ", e2[devOf["omegaPlus", 3]], ", no z ", e2[devOf["zfree", 3]]];
Put[<|"h" -> h1, "res" -> res, "nTop" -> nTop, "prec" -> prec|>, FileNameJoin[{myDir, "data", "e7-jz-d.m"}]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
