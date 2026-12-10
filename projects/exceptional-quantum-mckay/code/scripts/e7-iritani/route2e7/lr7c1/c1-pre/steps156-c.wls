(* steps156-c.wls [FOLDER ...] -- agent c1-pre, stage C1 (E7): NUMERICAL SANITY of the enclosures (the E7 analogue of E6's asym-c.wls).
   NOT PART OF THE PROOF: high-precision numerics without error control.
   FOLDER: an agent folder name under E7C1 (c1-node, c1-a12, c1-quart, c1-a3; the default is all four), the word mock (= c1-pre/mock), or an
   absolute path; every file FOLDER/data/enc-*.m is read (format of the brief, section 6).
   C1  the "truth": the eight critical values u_b(t) at t = 5, 6, 8, 10, 15, 20 (5 added to the brief's list) as roots of D(Lambda; t) from the CERTIFIED exact coefficient
       file (work/route2e7/cert7/data/e7-coef.m, sha256 359e0408...), by Newton at fixed precision 300 and 400 digits, started from track7's
       tracked values (state-A.m, 40 digits, tracker order 2, 4, 2', 1, 1', 2'', 3', 3).  Independent of the Levi reduction.  Compared with
       track7 (all six times) and with LR7/a1's exact fibre values (data/e7-corners-num.m, about 116 digits; t = 10, 15, 20); the product
       and the sum of the eight roots against a_0/a_8 and -a_7/a_8 (so they are all the roots).  Writes data/steps156-c-truth.m.
   C1b for all eight corners (no bounds file needed): theta_b = Log[u_b/(kappa_p lambda*_p (1 + c_p))] (principal), |theta_b|/s^(2 g_b);
       theta_b against the leading remainder R_b of LR7/a1 (e) at t = 15, 20 (relative 1e-2); the lift: (ell_cont - ell1_b - theta_b)/(2 pi i)
       is the integer N_b of LR7/a1, ell_cont = log|u| + i arg (track7's continued argument, principal at t = 1e-4).
   C2  for each bounds file: its fields against the corner table (gb, cb, lamstar, ell1, the exponents of Epoly >= 2 g_b, s0 >= e^{-t0/2});
       theta_b against E_b(t) = Epoly_b(e^{-t/2}); E_b(t) < |c_b(t)|/10 (resolution).
   C3  controls (must fall OUTSIDE the enclosure): c_b omitted; c_b with one wrong coefficient; the C pair swapped; the critical value of the
       wrong model (A1 <-> A2; A3 with +27/256); the lift N_b + 1. *)
Get[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]] <> "c1pre-lib.wl"];
e7c1Dir = StringReplace[ParentDirectory[c1Dir], "\\" -> "/"] <> "/";
argsC = Rest[$ScriptCommandLine];
folders = If[argsC === {}, {"c1-node", "c1-a12", "c1-quart", "c1-a3"}, argsC];
folderPath[f_] := Which[f === "mock", c1Dir <> "mock", StringStartsQ[f, "C:" | "c:" | "/" | "G:"], f, True, e7c1Dir <> f];
Print["steps156-c.wls   ", DateString[], "   bounds folders ", folders, "   (NUMERICAL SANITY, NOT PART OF THE PROOF)"];
tList = {5, 6, 8, 10, 15, 20};                 (* the brief asks for 6, 8, 10, 15, 20; t = 5 (the target t0) is added *)
P1 = 300; P2 = 400;

(* ---------------- C1: the truth ---------------- *)
section["C1  the critical values at t = 5, 6, 8, 10, 15, 20: Newton on D(Lambda; t) from the certified exact coefficients"];
coefFile = projDir <> "/work/route2e7/cert7/data/e7-coef.m";
chk["C1: the coefficient file is the certified one (sha256 359e0408...)", IntegerString[FileHash[coefFile, "SHA256"], 16, 64] === "359e04088bb6456ac0109c6397d6cb5222474eeb4d13b8dac06a65deeb5eb406"];
cf = Get[coefFile]; Kc = cf["K"]; coords = cf["coords"];
coefAt[t_, P_] := Module[{zp = N[Exp[2 Pi I Range[0, 31]/96], P + 40], q = N[Exp[t/2], P + 40]},
   Table[Module[{km = 2 Kc[[m + 1]]}, (coords[[m + 1]] . zp) . (q^Range[-km, km])], {m, 0, 8}]];
newton[cs0_, u0_, P_] := Block[{$MinPrecision = P, $MaxPrecision = P}, Module[{cs = SetPrecision[cs0, P], dcs, u = SetPrecision[u0, P], du = 1, it = 0},
    dcs = Table[m cs[[m + 1]], {m, 1, 8}];
    While[it < 40 && Abs[du] > 10^(-P + 12), it++; du = (cs . u^Range[0, 8])/(dcs . u^Range[0, 7])/u; u = u (1 - du)];
    {u, it, Abs[du]}]];
stA = Get[projDir <> "/work/route2e7/track7/state-A.m"];
trkNames = stA["names"];                                    (* tracker order *)
chk["C1: track7's tracker order is the corner table's tracker order", trkNames === corTab["trackerOrder"]];
trkCorner = cornerOfLabel /@ trkNames;
a1num = Get[projDir <> "/work/route2e7/lr7/a1/data/e7-corners-num.m"];
truth = <||>; argsTrk = <||>; uTrk = <||>;
Do[Module[{j, smp, cs1, cs2, r1, r2, dev12, devTrk, devA1, prodRel, sumRel, sep},
   j = First[Flatten[Position[stA["samples"][[All, 1]], x_ /; x == t]]];
   smp = stA["samples"][[j]];
   uTrk[t] = smp[[2]]; argsTrk[t] = smp[[5]];
   cs1 = coefAt[t, P1]; cs2 = coefAt[t, P2];
   r1 = Table[newton[cs1, smp[[2, b]], P1], {b, 8}];
   r2 = Table[newton[cs2, r1[[b, 1]], P2], {b, 8}];
   (* deviations at FIXED precision P2 (lower-precision operands padded by SetPrecision), so that they are actual numbers, not fuzzy zeros *)
   {dev12, devTrk, sep, prodRel, sumRel} = Block[{$MinPrecision = P2, $MaxPrecision = P2}, Module[{u2 = SetPrecision[r2[[All, 1]], P2], c2 = SetPrecision[cs2, P2]},
      {Max[Abs[SetPrecision[r1[[All, 1]], P2]/u2 - 1]], Max[Abs[u2/SetPrecision[smp[[2]], P2] - 1]],
       Min[Flatten[Table[Abs[u2[[a]]/u2[[b]] - 1], {a, 8}, {b, a + 1, 8}]]],
       Abs[(Times @@ u2)/(c2[[1]]/c2[[9]]) - 1], Abs[Total[u2]/(-c2[[8]]/c2[[9]]) - 1]}]];
   Print["  t = ", t, ": Newton iterations ", r1[[All, 2]], " / ", r2[[All, 2]], ";  |u_300/u_400 - 1| <= ", sfE[dev12], ";  |u/u_track7 - 1| <= ", sfE[devTrk],
    ";  min relative separation ", sfE[sep], ";  |prod u/(a0/a8) - 1| = ", sfE[prodRel], ", |sum u/(-a7/a8) - 1| = ", sfE[sumRel]];
   chk["C1 t = " <> ToString[t] <> ": Newton converged for all eight labels at 300 and 400 digits, agreeing to 1e-250; the eight roots are distinct", AllTrue[r2[[All, 3]], # < 10^-380 &] && dev12 < 10^-250 && sep > 10^-10];
   chk["C1 t = " <> ToString[t] <> ": the roots agree with track7's tracked values to 1e-35 (relative; label by label)", devTrk < 10^-35];
   chk["C1 t = " <> ToString[t] <> ": prod u_b = a_0/a_8 and sum u_b = -a_7/a_8 to 1e-200 (the eight roots are all the roots)", prodRel < 10^-200 && sumRel < 10^-200];
   If[KeyExistsQ[a1num["num"], t], Module[{devA},
      devA = Block[{$MinPrecision = P2, $MaxPrecision = P2}, Max[Table[Abs[SetPrecision[r2[[b, 1]], P2]/SetPrecision[a1num["num"][t][trkCorner[[b]]]["u"], P2] - 1], {b, 8}]]];
      Print["    against LR7/a1's exact fibre values (Levi corner maps, ~116 digits): max relative deviation ", sfE[devA]];
      chk["C1 t = " <> ToString[t] <> ": the roots agree with LR7/a1's corner values (data/e7-corners-num.m) to 1e-100, corner by corner", devA < 10^-100]]];
   truth[t] = AssociationThread[trkCorner, r2[[All, 1]]]], {t, tList}];
Put[<|"note" -> "agent c1-pre, steps156-c.wls: the eight critical values u_p(t) (keys: corners of LR7/a1) as roots of D(Lambda; t) from the certified exact coefficient file, Newton at 400 digits (NUMERICAL, not rigorous); labels by continuity from track7 (tracker order).",
   "u" -> truth|>, c1Dir <> "data/steps156-c-truth.m"];

(* ---------------- the first-order logs ---------------- *)
QsAt[t_, P_] := Table[Qv[k] -> N[Exp[I Pi marks[[k]]/24] Exp[-dd[[k]] t], P], {k, 7}];
rAt[t_, P_] := Global`r -> N[Exp[I Pi/12] Exp[-t/2], P];
cAt[p_, t_, P_, cOverride_: Automatic] := (If[cOverride === Automatic, cor[p]["c"], cOverride] /. QsAt[t, P]) /. rAt[t, P];
ell1[p_, t_, P_, cOverride_: Automatic, lamOverride_: Automatic] := Module[{lls},
   lls = If[lamOverride === Automatic, cor[p]["logLamStarCan"] /. rAt[t, P], Log[lamOverride /. rAt[t, P]]];
   N[cor[p]["level"] t + I Pi cor[p]["phaseOverPi"], P] + lls + Log[1 + cAt[p, t, P, cOverride]]];
thetaOf[u_, p_, t_, P_, cO_: Automatic, lO_: Automatic] := Log[u Exp[-ell1[p, t, P, cO, lO]]];
liftN = AssociationThread[trkCorner, corTab["NtrackerOrder"]];

(* ---------------- C1b: theta_b from the truth, for all eight corners (no bounds file needed) ---------------- *)
section["C1b  theta_b = Log[u_b/(kappa_p lambda*_p (1 + c_p))] from the truth, all corners: size, leading remainder of LR7/a1 (e), lifts"];
Print["  corner  t    |theta_b|      |theta_b|/s^(2g)   |c_b(t)|       |theta_b - R_b(t)|/|R_b(t)|   (R_b = leading remainder of LR7/a1 (e) along the path)"];
thetaTab = <||>;
Do[Module[{c = cor[p], th, sg, Rl, relR, idx, ellC, nB},
   th = thetaOf[truth[t][p], p, t, P2];
   sg = N[Exp[-c["g"] t], 30];                                     (* s^(2 g) *)
   Rl = cAt[p, t, P2, c["remainderLeading"]];
   relR = Abs[th - Rl]/Abs[Rl];
   thetaTab[{p, t}] = th;
   Print["  ", StringPadRight[p, 7], StringPadLeft[ToString[t], 3], "   ", StringPadRight[sfE[Abs[th]], 15], StringPadRight[sfE[Abs[th]/sg], 19], StringPadRight[sfE[Abs[cAt[p, t, 40]]], 15], sfE[relR]];
   idx = First[Flatten[Position[trkCorner, p]]];
   ellC = Log[Abs[uTrk[t][[idx]]]] + I argsTrk[t][[idx]];
   nB = (ellC - ell1[p, t, P2] - th)/(2 Pi I);
   chk["C1b " <> p <> " t = " <> ToString[t] <> ": the continued log (track7: log|u| + i arg, principal at t = 1e-4) has the lift N_b = " <> ToString[liftN[p]] <> " of LR7/a1 (|N - N_b| < 1e-8; arguments at 15 digits)",
    Abs[nB - liftN[p]] < 10^-8];
   If[t >= 15, chk["C1b " <> p <> " t = " <> ToString[t] <> ": theta_b agrees with the leading remainder R_b of LR7/a1 (e) to relative 1e-2 (so c_b and g_b of the table are right, numerically)", relR < 10^-2]]],
  {p, cornerNames}, {t, tList}];
Do[Print["  ", StringPadRight[p, 7], " max over t in ", tList, " of |theta_b|/s^(2 g_b) = ", sfE[Max[Table[Abs[thetaTab[{p, t}]]/N[Exp[-cor[p]["g"] t], 30], {t, tList}]]],
   "   (a certified E_b = K s^(2 g_b) + ... needs K above this)"], {p, cornerNames}];
Module[{p = "E2&E1", t = 20, th},
  th = thetaOf[truth[t][p], p, t, P2, 0];
  ctrl["C1b: with c_b omitted (E2&E1, t = 20) theta is far from the leading remainder (relative deviation > 1)", Abs[th - cAt[p, t, P2, cor[p]["remainderLeading"]]]/Abs[cAt[p, t, P2, cor[p]["remainderLeading"]]] > 1]];

(* ---------------- C2: the bounds files ---------------- *)
section["C2  the bounds files (every file is checked; several files for one corner, e.g. variants with different t0, are all compared)"];
encFiles = Flatten[Table[Module[{d = folderPath[f] <> "/data/"}, If[DirectoryQ[d], FileNames["enc-*.m", d], {}]], {f, folders}]];
Print["  bounds files found: ", Length[encFiles]];
Do[Print["    ", f, "   sha256 ", StringTake[IntegerString[FileHash[f, "SHA256"], 16, 64], 16], "..."], {f, encFiles}];
encList = {};
Do[Module[{a = Quiet[Get[f]], p},
   If[! AssociationQ[a], Print["  WARNING: ", f, " is not an Association; skipped"]; Continue[]];
   p = Which[MemberQ[cornerNames, a["corner"]], a["corner"], KeyExistsQ[cornerOfLabel, a["label"]], cornerOfLabel[a["label"]], True, $Failed];
   If[p === $Failed, Print["  NOTE: ", f, ": no recognised corner or label key (an auxiliary file?); skipped"]; Continue[]];
   If[StringContainsQ[ToString[a["note"]], "MOCK"], Print["  NOTE: ", f, " is a MOCK file (not certified)"]];
   AppendTo[encList, Join[a, <|"cornerKey" -> p, "file" -> f, "tag" -> p <> " [" <> FileNameTake[f] <> "]"|>]]], {f, encFiles}];
If[encList === {}, Print["  NO ENCLOSURE FILES FOUND: only the truth (C1, C1b) was checked"]];
userSym[e_] := Union[Cases[e, _Symbol?(! MemberQ[{"System`"}, Context[#]] &), {0, Infinity}, Heads -> False]];
evalAtT[e_, t_, P_] := Which[Head[e] === Function, N[e[t], P], Length[userSym[e]] == 1, N[e /. First[userSym[e]] -> t, P], Length[userSym[e]] == 0, N[e, P], True, $Failed];
EofT[a_, t_] := Module[{sv = userSym[a["Epoly"]]}, If[sv === {}, N[a["Epoly"], 50], N[a["Epoly"] /. First[sv] -> Exp[-t/2], 50]]];
rows = {};
Do[Module[{p = a["cornerKey"], tag = a["tag"], c, Ep, sv, cr, tUse},
   c = cor[p]; Ep = a["Epoly"]; sv = userSym[Ep];
   chk["C2 " <> tag <> ": Epoly is a polynomial in one symbol with non-negative exact rational coefficients and all exponents >= 2 g_b = " <> ToString[2 c["g"]],
    Length[sv] <= 1 && (sv === {} || (PolynomialQ[Ep, First[sv]] && (cr = CoefficientRules[Ep, sv]; AllTrue[cr, (Element[#[[2]], Rationals] && #[[2]] >= 0 && #[[1, 1]] >= 2 c["g"]) &])))];
   chk["C2 " <> tag <> ": gb = " <> ToString[c["g"], InputForm] <> " (the corner table)", a["gb"] === c["g"]];
   chk["C2 " <> tag <> ": t0 = " <> ToString[a["t0"], InputForm] <> " <= 6 and s0 >= e^{-t0/2} (numerical)", NumericQ[a["t0"]] && a["t0"] <= 6 && NumericQ[a["s0"]] && N[a["s0"], 30] >= N[Exp[-a["t0"]/2], 30]];
   If[KeyExistsQ[a, "cb"] && FreeQ[a["cb"], x_Symbol /; (Context[x] =!= "System`" && x =!= Global`r && x =!= Global`Qv)],
    chk["C2 " <> tag <> ": cb = c_p of the corner table (symbolic)", Expand[a["cb"] - c["c"]] === 0],
    Print["  (", tag, ": cb not in the symbols Qv[k], r: compared numerically below only through ell1)"]];
   If[KeyExistsQ[a, "lamstar"], chk["C2 " <> tag <> ": lamstar = lambda*_p of the corner table", Expand[a["lamstar"] - c["lamStar"]] === 0]];
   tUse = Select[tList, # >= a["t0"] &];
   Do[Module[{u = truth[t][p], th, E, cabs, e1, nB, ellC, idx, e1f},
      e1 = ell1[p, t, P2];
      th = thetaOf[u, p, t, P2];
      E = EofT[a, t];
      cabs = Abs[cAt[p, t, 50]];
      idx = First[Flatten[Position[trkCorner, p]]];
      ellC = Log[Abs[uTrk[t][[idx]]]] + I argsTrk[t][[idx]];
      nB = (ellC - e1 - th)/(2 Pi I);
      e1f = If[KeyExistsQ[a, "ell1"], evalAtT[a["ell1"], t, 60], Missing[]];
      AppendTo[rows, {tag, t, Abs[th], E, cabs, nB}];
      chk["C2 " <> tag <> " t = " <> ToString[t] <> ": the critical value lies in the enclosure, |theta_b| <= E_b(t)  (|theta| = " <> sfE[Abs[th]] <> ", E = " <> sfE[E] <> ")", Abs[th] <= E];
      chk["C2 " <> tag <> " t = " <> ToString[t] <> ": the enclosure resolves the first correction, E_b(t) < |c_b(t)|/10", E < cabs/10];
      If[! MissingQ[e1f] && e1f =!= $Failed,
       chk["C2 " <> tag <> " t = " <> ToString[t] <> ": the file's ell1 equals the corner table's ell1 (1e-40)", Abs[e1f - e1] < 10^-40]];
      (* ---- controls ---- *)
      Module[{thNoC, cWrong, thWrong, lamWrong, thLam},
       thNoC = thetaOf[u, p, t, P2, 0];
       ctrl["C3 " <> tag <> " t = " <> ToString[t] <> ": without c_b the value falls outside the enclosure", Abs[thNoC] > E];
       cWrong = Switch[p, "C-", -Global`r (2 Qv[2] + Qv[4] + Qv[7]), "C+", Global`r (2 Qv[2] + Qv[4] + Qv[7]), "E2&E1", -Qv[1]/2 - Qv[2], "p1", -Qv[1],
         "E4&E5", -Qv[4] - Qv[5]/2, "E5&E6", -3 Qv[5]/2 - Qv[6]/3, "p6", -Qv[6], "p7", -Qv[7]];
       thWrong = thetaOf[u, p, t, P2, cWrong];
       ctrl["C3 " <> tag <> " t = " <> ToString[t] <> ": with a wrong coefficient in c_b (" <> ToString[InputForm[cWrong]] <> ") it falls outside", Abs[thWrong] > E];
       lamWrong = Switch[c["model"], "A1", 4/27, "A2", -1/4, "A3", 27/256, "C", If[p === "C-", (1 + Global`r)^2, (1 - Global`r)^2]];
       thLam = thetaOf[u, p, t, P2, Automatic, lamWrong];
       ctrl["C3 " <> tag <> " t = " <> ToString[t] <> ": with the critical value of the wrong model (" <> ToString[InputForm[lamWrong]] <> ") it falls outside", Abs[thLam] > E];
       ctrl["C3 " <> tag <> " t = " <> ToString[t] <> ": the lift N_b + 1 falls outside (|ell_cont - ell1 - 2 pi i (N_b + 1)| > E_b)", Abs[ellC - e1 - 2 Pi I (liftN[p] + 1)] > E]]],
    {t, tUse}]], {a, encList}];
(* the C pair swapped: every C- file against every C+ file *)
Do[If[am["cornerKey"] === "C-" && ap["cornerKey"] === "C+",
   Do[If[t >= Max[am["t0"], ap["t0"]],
     ctrl["C3 t = " <> ToString[t] <> ": the C pair swapped (u_{C+} against " <> am["tag"] <> ", u_{C-} against " <> ap["tag"] <> ") falls outside",
      Abs[thetaOf[truth[t]["C+"], "C-", t, P2]] > EofT[am, t] && Abs[thetaOf[truth[t]["C-"], "C+", t, P2]] > EofT[ap, t]]], {t, tList}]], {am, encList}, {ap, encList}];

section["C4  table: |theta_b| against E_b(t)"];
Print["  file                                   t    |theta_b|      E_b(t)        |theta|/E_b    |c_b(t)|       lift N (continued log; should be an integer)"];
Do[Print["  ", StringPadRight[r[[1]], 38], StringPadLeft[ToString[r[[2]]], 3], "   ", StringPadRight[sfE[r[[3]]], 15], StringPadRight[sfE[r[[4]]], 14], StringPadRight[sfE[r[[3]]/r[[4]]], 15],
   StringPadRight[sfE[r[[5]]], 15], N[Chop[r[[6]], 10^-12], 12]], {r, rows}];
Do[Module[{sel = Select[rows, #[[1]] == tg &]}, If[sel =!= {}, Print["  ", StringPadRight[tg, 38], " max |theta|/E_b over t = ", sel[[All, 2]], ": ", sfE[Max[sel[[All, 3]]/sel[[All, 4]]]]]]], {tg, Union[rows[[All, 1]]]}];
Print["  bounds files compared: ", Length[encList], ";  corners covered: ", Union[#["cornerKey"] & /@ encList], " of 8"];
summaryExit[];
