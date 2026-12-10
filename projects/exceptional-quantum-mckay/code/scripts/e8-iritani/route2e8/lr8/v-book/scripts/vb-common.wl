(* vb-common.wl -- agent v-book: inputs, checks bookkeeping, corner table, J-basis columns, the identity test.  Loaded by vb-book.wls, vb-attack.wls, vb-geom.wls. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];

proj = Global`pkgVProj;
lr8 = (Global`pkgVSP <> "/lr8");
fDef = proj <> "/cluster/e8-track-final/e8-track-survey/work/route2e8/cert8/tracker/data/e8-defdata.m";
fS215 = proj <> "/work/route2e8/o2/s215/data/e8-s215.m"; fS215w = proj <> "/work/route2e8/o2/s215/e8-s215.wls";
fK2 = proj <> "/work/eki/data/e8lg-k2.m"; fGD = proj <> "/scripts/data/e8/e8-group-data.m";
fA1 = lr8 <> "/a1/e8-corners.m"; fA2 = lr8 <> "/a2/e8-corner-integrals.m"; fP3 = lr8 <> "/p3/e8-JZ-leading.m";
expectSha = <|fDef -> "cf25a98763f63b085c9d7a9df43bdf903db0d0f27ab0b5aa4384d8722a8518a0", fS215 -> "83a5311a94052cc4d750bbe153c7c63e7610e29f492ed44adfa67fcdb8a5836a",
   fS215w -> "999da24dbbc6b1380ca66a1fa70baf83338b6bbd46ae50299115ae6ee5e37034", fK2 -> "75efd75d0c87c94edefad320f3075e7e16192d63ad1601a652b5b133e57e801f",
   fGD -> "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550", fA1 -> "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896",
   fA2 -> "50b7501377020c3383458885ccd3e29f33998bd8246ae508cb342065fb12d8f2", fP3 -> "3f1f791a3864972c77c4b57f8305c9cbc29526a623df06932ecd42219c52554a"|>;

loadInputs[] := (
   gd = Association[Global`pkgGet[fGD]]; vbCart = gd["Cart"];
   a2 = Global`pkgGet[fA2]; vbLoadA2[a2];
   a1 = Global`pkgGet[fA1];
   def = Global`pkgGet[fDef]; labs = def["labels"]; ref = def["ref"]; strs = def["strings"];
   s215 = Global`pkgGet[fS215]; Rq = s215["R"] /. Global`qQ -> q;
   k2 = Association[Global`pkgGet[fK2]]; LP = k2["LP"]; LW = k2["LW"]; LR = k2["LR"]; AC = k2["AinvClosed"]; ptNames = k2["ptNames"];
   dimOf = AssociationThread[{"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"} -> {1, 2, 2, 3, 3, 4, 4, 5, 6}];
   Do[Module[{lab = labs[[j]], cn, c, ty, roots},
      cn = a1["cornerOfLabel"][lab]; c = a1["corners"][cn]; ty = c["model"];
      roots = ToExpression /@ StringCases[ToString[c["modelRoots"]], "a" ~~ d : DigitCharacter :> d];
      vbC[j] = <|"name" -> cn, "label" -> lab, "type" -> ty, "col" -> If[ty === "C", None, First[FirstPosition[ptNames, cn]]],
        "betas" -> (UnitVector[8, #] & /@ roots), "level" -> c["level"], "phase" -> c["phaseOverPi"],
        "imLS" -> If[ty === "C", 0, Im[c["logLambdaStarCanonical"]]], "reLS" -> If[ty === "C", 0, Re[c["logLambdaStarCanonical"]]],
        "arm" -> ToString[c["arm"]], "pos" -> c["position"], "Nb" -> c["Nb"]|>], {j, 9}];
   vbChart = vbMakeCharts[];
   refAt[t_] := SelectFirst[ref, Abs[#[[1]] - t] < 10^-9 &][[2]];
   Gcol = Table[Module[{w = k2["wts"][[p]]}, Gamma[-w[[1]] hh/2] Gamma[-w[[2]] hh/2]/Gamma[-hh]], {p, 7}];);

(* the rows -> (C | W, R) and the 81 Laurent identities *)
cwr[rows_] := Table[Join[rows[[b, 1 ;; 7]], {-(rows[[b, 8]] + rows[[b, 9]]), 2 I rows[[b, 9]]}], {b, 9}];
laurentDiff[rows_] := Module[{X = cwr[rows]}, Table[Expand[Sum[Rq[[k, b]] X[[b, c]], {b, 9}] - Which[c <= 7, LP[[c, k]], c == 8, LW[[k]], True, LR[[k]]]], {k, 9}, {c, 9}]];
nBadOf[rows_] := 81 - Count[Flatten[laurentDiff[rows]], 0];
Mof[rows_] := Module[{X = cwr[rows]}, Table[Join[Table[X[[b, p]] Gcol[[p]]/zz, {p, 7}], {(2 X[[b, 8]] HarmonicNumber[-1 - hh] + Pi X[[b, 9]])/zz, X[[b, 8]]}], {b, 9}]];

(* the nine strings at a time t (or with given logs L and offsets Nj): events by the arc reading, with the vertex alterations applied *)
skelAt[L_, Nj_] := Table[vbSkeleton[L, strs[[j]], Nj], {j, 9}];
runAll[evsList_] := Table[vbRun[evsList[[j]]], {j, 9}];
rowsOf[runs_, signs_ : None] := Table[(If[signs === None, 1, signs[[b]]]) Join[runs[[b]]["row"], {runs[[b]]["cplus"], runs[[b]]["cminus"]}], {b, 9}];
