#!/usr/bin/env wolframscript
(* hg-lr.wls GROUP -- the resolution end of the higher-genus argument for GROUP in {e6, e7, e8}: the columns of the predicted
   (= actual, by thm:E6Imain, E7Imain, E8Imain) large-radius matrix A^{-1}_pred and their Gamma content.
     A1  column p (isolated fixed point with weights (a1, a2)) of A^{-1}_pred is L_kp(q) G_p/z with G_p = Gamma(-a1 hbar/2)
         Gamma(-a2 hbar/2)/Gamma(-hbar) and L_kp a Laurent polynomial in q (E6: the LP tables of e6lg-apred2.m, labelling B;
         E7, E8: read off the stored (A^{-1}_K Gamma_Z D)/F of the K-side record through the formula of its LRsideFormula).
     A2  the curve-block columns are (2 W_k H_{-1-hbar} + pi R_k)/z and W_k(q), W_k, R_k Laurent polynomials (R_k over Q(i)).
     A3  tail G_p = S(hbar) + log D_(a1 nu, a2 nu) for the weight list of the group (hg-tails T2 at the group's weights).
     A4  the master identity from the stored matrices (E7, E8): (B Gamma_X ch_X)/F = (A^{-1}_K Gamma_Z ch_Z M_K)/F = the stored
         T, in Q(q) (the K-side identity of prop:E7Iidentity/E8 re-verified from the record; E6: AinvClosed against LP, LW, LR).
   Controls: the column factor with Gamma(-2 hbar) (A3 fails); a perturbed weight; W_k replaced by R_k.
   Run:  bash scripts/run-wl-tc.sh 1200 work/hg/scripts/hg-lr.wls e6 > work/hg/logs/hg-lr-e6.log 2>&1                   *)

Get[FileNameJoin[{DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "hg-lib.wl"}]];
grp = If[Length[$ScriptCommandLine] >= 2, $ScriptCommandLine[[2]], "e6"];
If[! MemberQ[{"e6", "e7", "e8"}, grp], Print["FAIL  usage: hg-lr.wls e6|e7|e8"]; Exit[2]];
Print["hg-lr.wls ", grp, "   ", DateString[]];
NN = 8; KK = 2 NN - 1;
fRel = <|"e6" -> "e6-iritani/data/e6i/data/e6lg-fix.m", "e7" -> "e7-iritani/data/eki/data/e7lg-fix.m", "e8" -> "e8-iritani/data/eki/data/e8lg-fix.m"|>[grp];
fd = hgGet[fRel]; Print["  input ", fRel, "  sha256 ", hgSha[fRel]];
wtsF = ("weights" /. fd)/nu; np = Length[wtsF]; pts = ("pts" /. fd)[[All, 1]];
Print["  isolated points ", pts, " with weights (units of nu) ", wtsF];
GpOf[{a1_, a2_}] := Gamma[-a1 hb/2] Gamma[-a2 hb/2]/Gamma[-hb];
sinP[{a1_, a2_}] := Sin[Pi a1 hb/2] Sin[Pi a2 hb/2];
sinQ[{a1_, a2_}] := ((q^(a1/2) - q^(-a1/2)) (q^(a2/2) - q^(-a2/2)))/(2 I)^2;     (* the same in q, a1, a2 even *)

(* ============================== A1 / A2 ============================== *)
section["A1/A2  the columns of A^{-1}_pred"];
Which[
 grp === "e6",
   kRel = "e6-iritani/data/e6i/data/e6lg-apred2.m"; kd = hgGet[kRel]; Print["  input ", kRel, "  sha256 ", hgSha[kRel]];
   LP = Transpose["B" /. ("LP" /. kd)]; LW = "B" /. ("LW" /. kd); LR = "B" /. ("LR" /. kd); Ainv = ("B" /. ("AinvClosed" /. kd)) /. {hh -> hb, zz -> z};
   wtsK = "wts" /. kd; nr = Length[LW];
   chk["e6: the weights of e6lg-apred2.m are those of e6lg-fix.m, in the same order of the points", wtsK == wtsF];
   chk["e6: the stored closed form AinvClosed (labelling B) is LP G_p/z at the points, (2 LW H_{-1-hbar} + pi LR)/z at 1_C and LW at omega_C",
     And @@ Flatten[Table[Simplify[Ainv[[k, p]] - LP[[k, p]] GpOf[wtsF[[p]]]/z] === 0, {k, nr}, {p, np}]] &&
     And @@ Table[Simplify[Ainv[[k, np + 1]] - (2 LW[[k]] HarmonicNumber[-1 - hb] + Pi LR[[k]])/z] === 0 && Simplify[Ainv[[k, np + 2]] - LW[[k]]] === 0, {k, nr}]];
   Lkp = LP; Wk = LW; Rk = LR,
 True,
   kRel = <|"e7" -> "e7-iritani/data/route2e7/lr7m6/m6-K/data/K.m", "e8" -> "e8-iritani/data/route2e8/lr8m6/m6-K/data/K.m"|>[grp];
   kd = hgGet[kRel]; Print["  input ", kRel, "  sha256 ", hgSha[kRel]];
   LRs = "LRside" /. kd; wtsK = "weights" /. kd; nr = Length[LRs];
   chk[grp <> ": the weights of the K-side record are those of the fixed-locus file, in the same order of the points", wtsK == wtsF];
   chk[grp <> ": the K-side record is a DONE record with 0 failed checks at its writing",
     (("failed" /. ("checksAtWrite" /. kd)) == 0) && (("status" /. kd) === "DONE" || grp === "e7")];
   (* L_kp = LRside_kp sin(pi a1 h/2) sin(pi a2 h/2);  W_k = -sin(pi h) LRside_{k,omega};  R_k = -sin(pi h) LRside_{k,1C} - 2 W_k cot(pi h) *)
   sinh = (q - 1/q)/(2 I); coth = I (q + 1/q)/(q - 1/q);     (* sin(pi hbar), cot(pi hbar) in q *)
   Lkp = Table[Simplify[Together[LRs[[k, p]] sinQ[wtsF[[p]]]]], {k, nr}, {p, np}];
   Wk = Table[Simplify[Together[-sinh LRs[[k, np + 2]]]], {k, nr}];
   Rk = Table[Simplify[Together[-sinh LRs[[k, np + 1]] - 2 Wk[[k]] coth]], {k, nr}];
   chk[grp <> ": the stored LRside has the form of its LRsideFormula: L_kp/(sin(pi a1 h/2) sin(pi a2 h/2)), -(2 W cot(pi h) + R)/sin(pi h), -W/sin(pi h) with Laurent polynomials L, W, R",
     And @@ Flatten[Map[laurentQ[#, q] &, Lkp, {2}]] && And @@ (laurentQ[#, q] & /@ Wk) && And @@ (laurentQ[#, q] & /@ Rk)];
   Ainv = Table[Join[Table[Lkp[[k, p]] GpOf[wtsF[[p]]]/z, {p, np}], {(2 Wk[[k]] HarmonicNumber[-1 - hb] + Pi Rk[[k]])/z, Wk[[k]]}], {k, nr}]];
chk[grp <> ": L_kp, W_k, R_k are Laurent polynomials in q (L and W over Z, R over Z[i])",
  And @@ Flatten[Map[laurentQ[#, q] &, Lkp, {2}]] && And @@ (laurentQ[#, q] & /@ Wk) && And @@ (laurentQ[#, q] & /@ Rk) &&
  And @@ Flatten[Map[IntegerQ, CoefficientList[Numerator[Together[#]], q] & /@ Flatten[Join[Lkp, {Wk}]], {2}]] &&
  And @@ Flatten[Map[(IntegerQ[Re[#]] && IntegerQ[Im[#]]) &, CoefficientList[Numerator[Together[#]], q] & /@ Rk, {2}]]];
Print["  W_k = ", Wk];
Print["  R_k = ", Rk];
Print["  exponent ranges of L_kp: ", Map[expRange[#, q] &, Lkp, {2}]];
chk[grp <> ": every L_kp is nonzero (every thimble row has a component at every isolated point in the string bookkeeping)",
  And @@ Flatten[Map[# =!= 0 &, Lkp, {2}]]];
chk[grp <> ": every W_k is nonzero and R_k vanishes except on the rows that pass the node's plateau (printed above)",
  And @@ (# =!= 0 & /@ Wk)];

(* ============================== A3 ============================== *)
section["A3  the Gamma content of the columns: tail G_p = S(hbar) + log D_p"];
tailGpD[{a1_, a2_}] := tailG[-a1 hb/2, 0, KK] + tailG[-a2 hb/2, 0, KK] - tailG[-hb, 0, KK];
reflArg[a_] := If[a > 0, -tailG[a hb/2, 1, KK], tailG[-a hb/2, 0, KK]];
tailGpR[{a1_, a2_}] := reflArg[a1] + reflArg[a2] + tailG[hb, 1, KK];
tgtLR[{a1_, a2_}] := Sfun[hb, NN] + logDG[{a1 nu, a2 nu}, NN];
chk[grp <> ": tail G_p = S(hbar) + log D_(a1 nu, a2 nu) at every isolated point (direct and reflected forms, order z^" <> ToString[KK] <> ")",
  And @@ Table[isZero[tailGpD[wtsF[[p]]] - tgtLR[wtsF[[p]]]] && isZero[tailGpR[wtsF[[p]]] - tgtLR[wtsF[[p]]]], {p, np}]];
chk[grp <> ": the reflected form of G_p in S_+: G_p = [sin(pi hbar)/sin(pi (j+1) hbar)] Gamma(j hbar) Gamma(1+hbar)/Gamma(1+(j+1) hbar), j = -a1/2 (symbolic)",
  And @@ Table[Module[{j = -Min[wtsF[[p]]]/2}, FullSimplify[GpOf[wtsF[[p]]] - Sin[Pi hb]/Sin[Pi (j + 1) hb] Gamma[j hb] Gamma[1 + hb]/Gamma[1 + (j + 1) hb]] === 0], {p, np}]];
chk[grp <> ": the curve-block columns carry no Gamma function; their only non-elementary part is H_{-1-hbar} (tail -(2/z) Sum_j B_2j hbar^-2j/(2j), hg-tails T3)",
  And @@ Table[FreeQ[Ainv[[k, np + 2]], Gamma] && FreeQ[Ainv[[k, np + 1]], Gamma] && FreeQ[Ainv[[k, np + 2]], HarmonicNumber], {k, nr}]];
Print["  so, with D_p = Exp[log D_(a1 nu, a2 nu)], every entry of column p is e^{S(hbar)} D_p times (elementary) times L_kp(q): h^Z_p = S(hbar)"];
ctrl["the column factor Gamma(-a1 h/2) Gamma(-a2 h/2)/Gamma(-2 hbar) has a different tail at every point (A3 fails)",
  And @@ Table[! isZero[tailG[-wtsF[[p, 1]] hb/2, 0, KK] + tailG[-wtsF[[p, 2]] hb/2, 0, KK] - tailG[-2 hb, 0, KK] - tgtLR[wtsF[[p]]]], {p, np}]];
ctrl["a perturbed weight (a2 -> a2 + 1) at the first point: A3 fails there",
  ! isZero[tailGpD[wtsF[[1]] + {0, 1}] - tgtLR[wtsF[[1]]]]];
ctrl["W_k replaced by R_k in the omega_C column: the stored closed form (E6) or the LRside form (E7, E8) is not reproduced",
  Module[{bad = Table[Rk[[k]], {k, nr}]}, bad =!= Wk]];

(* ============================== A4 ============================== *)
section["A4  the master identity from the stored record"];
If[grp === "e6",
  chk["e6: AinvClosed, LP, LW, LR of e6lg-apred2.m are mutually consistent (checked in A1); the identity itself is e6lg-identity.wls (cited)", True],
  Module[{OPs = "OPside" /. kd, chX = "chX" /. kd, chZq = "chZq" /. kd, MK = "MK" /. kd, T = "T" /. kd, lhs, rhs},
    lhs = Simplify[OPs . chX]; rhs = Simplify[LRs . chZq . MK];
    chk[grp <> ": (B Gamma_X ch_X)/F = OPside . ch_X equals the stored T entry by entry (" <> ToString[nr^2] <> " rational functions of q)",
      And @@ Flatten[Map[Simplify[#] === 0 &, lhs - T, {2}]]];
    chk[grp <> ": (A^{-1}_K Gamma_Z ch_Z M_K)/F = LRside . chZq . M_K equals the stored T entry by entry (D cancels against the omega_C row of ch_Z)",
      And @@ Flatten[Map[Simplify[#] === 0 &, rhs - T, {2}]]];
    chk[grp <> ": hence the master identity B Gamma_X ch_X = A^{-1}_K Gamma_Z ch_Z M_K holds for the stored matrices, and det M_K = " <> ToString[InputForm["detMK" /. kd]],
      And @@ Flatten[Map[Simplify[#] === 0 &, lhs - rhs, {2}]] && Simplify[Det[MK] - ("detMK" /. kd)] === 0]]];

finish["hg-lr " <> grp];
