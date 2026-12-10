(* c1pre-lib.wl -- agent c1-pre (E7 large radius, stage C1, workflow 2), 7 Oct 2026.  Shared definitions for steps156-a/b/c.wls.
   Read-only inputs (absolute paths under PROJECT, never written):
     scripts/data/e7/e7-group-data.m, e7-orbits.m          (Cartan matrix, marks, positive roots, the seven fundamental orbits)
     work/route2e7/lr7/a1/e7-corners.m                     (the corner table of agent a1)
     work/route2e7/lr7/a1/data/e7-levi.m                   (the Levi form S_i = s_i + R_i of agent a1)
   Conventions (as LR7/a1): x_k = <alpha_k, X>, X(t) = xi + t d, <alpha_k, xi> = -2 pi i marks_k/48, dd = (1,1,1,2,3,4,5);
   Q_k = e^{-x_k} = e^{pi i marks_k/24} s^(2 dd_k), s = e^{-t/2}; r = e^{-x_3/2} = e^{pi i/12} s; weights in ROOT coordinates,
   <c, X> = c . x; w_j = e^{<omega_j, X' - X>}.  The script folder is found from First[$ScriptCommandLine] (the launcher evaluates a copy). *)

$HistoryLength = 0;
projDir = Global`pkgVProj;
c1Dir = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
c1Dir = StringReplace[c1Dir, "\\" -> "/"];
If[! StringEndsQ[c1Dir, "/"], c1Dir = c1Dir <> "/"];
If[! Global`pkgFileExistsQ[c1Dir <> "c1pre-lib.wl"], Print["FAIL  cannot locate the script folder (", c1Dir, ")"]; Exit[3]];

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s]";
section[s_] := (Print[""]; Print["=== ", s, tmL[]]);
sfE[x_] := If[x == 0, "0", ToString[NumberForm[N[x, 4], 4, ExponentFunction -> (If[-3 <= # <= 3, Null, #] &), NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0lib, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------------- group data ---------------- *)
gd7 = Global`pkgGet[projDir <> "/scripts/data/e7/e7-group-data.m"];
Cart = "Cart" /. gd7; marks = "marks" /. gd7; posRoots = "posRoots" /. gd7;
fw = Inverse[Cart];                                      (* rows = root coordinates of omega_1..omega_7 *)
orbs7 = Sort /@ ("orbits" /. Global`pkgGet[projDir <> "/scripts/data/e7/e7-orbits.m"]);
dd = {1, 1, 1, 2, 3, 4, 5};
QQ = Array[Qv, 7];

(* ---------------- the corner table ---------------- *)
corTab = Global`pkgGet[projDir <> "/work/route2e7/lr7/a1/e7-corners.m"];
cornerNames = {"C-", "C+", "E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7"};
cor[p_] := corTab["corners"][p];
labelOf = AssociationThread[cornerNames, cor[#]["label"] & /@ cornerNames];
cornerOfLabel = corTab["cornerOfLabel"];

(* ---------------- the Levi form (agent a1) ---------------- *)
levData = Global`pkgGet[projDir <> "/work/route2e7/lr7/a1/data/e7-levi.m"];
S7 = levData["S"]; s7 = levData["s"]; R7 = levData["R"];
(* arm variables as Laurent monomials in w (definitions of LR7/a1 section 0) *)
eW = {wv[1], Qv[1] wv[2]/wv[1], Qv[1] Qv[2] wv[3]/wv[2]};
fW = {wv[6], Qv[6] wv[5]/wv[6], Qv[6] Qv[5] wv[4]/wv[5], Qv[6] Qv[5] Qv[4] wv[3]/wv[4]};
gW = {wv[7], Qv[7] wv[3]/wv[7]};
leviToW = {aS[1] -> Total[eW], aS[2] -> SymmetricPolynomial[2, eW]/Qv[1], bS[1] -> Total[fW], bS[2] -> SymmetricPolynomial[2, fW]/Qv[6],
   bS[3] -> SymmetricPolynomial[3, fW]/(Qv[6]^2 Qv[5]), gS -> Total[gW], W3 -> wv[3]};
(* the orbit sum S_i(Q, w) = sum over omega in W(omega_i) of Q^(omega_i - omega) w^(Cart . omega) *)
SofQw[i_] := Total[(Times @@ (QQ^(fw[[i]] - #))) (Times @@ (Array[wv, 7]^(Cart . #))) & /@ orbs7[[i]]];

(* ---------------- majorants in s (exact) ---------------- *)
(* |Q_k| = s^(2 dd_k), |r| = s along the path; majorant of a polynomial in Q_k, r with exact coefficients: sum |coef| s^(order) *)
majS[p_] := Module[{e = Expand[p], cr},
   If[e === 0, Return[0]];
   cr = CoefficientRules[e, Join[QQ, {Global`r}]];
   If[! AllTrue[cr[[All, 2]], (NumericQ[#] && Element[#, Algebraics]) &], Print["majS: non-numeric coefficient"]; Abort[]];
   Total[Abs[#[[2]]] Global`s^(#[[1]] . Join[2 dd, {1}]) & /@ cr]];
(* certified rational s0 >= e^{-t0/2}: a partial sum of the exponential series (all terms positive) exceeds 1/s0 *)
s0Of[t0_] := Module[{e0 = Ceiling[N[Exp[-t0/2], 30] 10^6 + 1]/10^6},
   If[! (Sum[(t0/2)^k/k!, {k, 0, 60}] > 1/e0), Print["s0Of: certificate failed"]; Abort[]]; e0];
expLower[x_, K_: 60] := Sum[x^k/k!, {k, 0, K}];          (* for x >= 0 rational: a lower bound of e^x *)
(* certified upper bound x (rational, step 10^-6) of log y for a rational y >= 1:  expLower[x] > y  implies e^x > y *)
logUpper[y_] := If[y == 1, 0, Module[{x = Ceiling[N[Log[y], 30] 10^6 + 1]/10^6}, If[! (expLower[x] > y), Print["logUpper: certificate failed for ", y]; Abort[]]; x]];

(* ---------------- Step 5: the level-separation margins (exact rationals) ---------------- *)
absLam = <|"C-" -> 1, "C+" -> 1, "E2&E1" -> 1/4, "p1" -> 4/27, "E4&E5" -> 1/4, "E5&E6" -> 4/27, "p6" -> 27/256, "p7" -> 1/4|>;   (* |lambda*_p| at r = 0 *)
isC[p_] := MemberQ[{"C-", "C+"}, p];
levTab = AssociationThread[cornerNames, cor[#]["level"] & /@ cornerNames];
cbarTab = AssociationThread[cornerNames, majS[cor[#]["c"]] & /@ cornerNames];
(* marginsFor[t0, lev, ck]: s0 = s0Of[t0]; delta_p = cbar_p(s0)/(1 - cbar_p(s0)) (+ 2 s0/(1 - s0) at C-+); for the 27 pairs other than the C pair,
   a = the corner of the lower level (by the level table lev), margin = (L_b - L_a) t0 - U_ab - delta_a - delta_b, U_ab >= |log y_ab| certified.
   ck = chk (registered checks) or (TrueQ[#2] &) (silent). *)
marginsFor[t0_, lev_, ck_] := Module[{s0, delta, pairs},
   s0 = s0Of[t0];
   ck["B1 t0 = " <> ToString[t0] <> ": s0 = " <> ToString[s0, InputForm] <> " >= e^{-t0/2} (exact: sum_{k<=60} (t0/2)^k/k! > 1/s0; all terms positive)", Sum[(t0/2)^k/k!, {k, 0, 60}] > 1/s0];
   ck["B1 t0 = " <> ToString[t0] <> ": cbar_p(s0) < 1/2 for every corner and s0 < 1/2 (Log(1 + c_p) and Log(1 -+ r) are principal, continuous, and the bounds apply)",
    AllTrue[cornerNames, (cbarTab[#] /. Global`s -> s0) < 1/2 &] && s0 < 1/2];
   delta = AssociationThread[cornerNames, Module[{cb = cbarTab[#] /. Global`s -> s0}, cb/(1 - cb) + If[isC[#], 2 s0/(1 - s0), 0]] & /@ cornerNames];
   pairs = Flatten[Table[If[Sort[{cornerNames[[i]], cornerNames[[j]]}] =!= Sort[{"C-", "C+"}],
       Module[{a, b, y, U},
        {a, b} = SortBy[{cornerNames[[i]], cornerNames[[j]]}, lev];
        y = absLam[b]/absLam[a];
        U = logUpper[Max[y, 1/y]];
        {<|"a" -> a, "b" -> b, "labelA" -> labelOf[a], "labelB" -> labelOf[b], "La" -> lev[a], "Lb" -> lev[b], "y" -> y, "U" -> U,
          "deltaA" -> delta[a], "deltaB" -> delta[b], "margin" -> (lev[b] - lev[a]) t0 - U - delta[a] - delta[b]|>}], {}], {i, 8}, {j, i + 1, 8}], 2];
   ck["B1 t0 = " <> ToString[t0] <> ": the 27 pairs of corners other than the C pair lie on different levels; every log bound U_ab is certified: U = 0 if y = 1, else sum_{k<=60} U^k/k! > max(y, 1/y)",
    Length[pairs] == 27 && AllTrue[pairs, #["La"] < #["Lb"] &] && AllTrue[pairs, If[#["y"] == 1, #["U"] == 0, expLower[#["U"]] > Max[#["y"], 1/#["y"]]] &]];
   <|"t0" -> t0, "s0" -> s0, "delta" -> delta, "pairs" -> pairs|>];
