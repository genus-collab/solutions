(* e7-basis.wls -- exact R_E7, STEP 4, the CERTIFIED CHECK (the structural argument is E6's lem:E6Inorm, in notes/R-E7-proof.txt):
   at t = 1/10000 (the end of the certified start piece of the FINAL run), for every label b, the image P_b in the l-plane of the horizontal ray
   rho_b = u_b + (-1)^k0 [0, inf) (the thimble path of the decomposition lemma, at height index k0(b)) and the certified straight string S_b
   (start l_b + 2 pi i nStart(b), far end log 50 + max_c Re l_c + i pi k0(b)) are homotopic in the l-plane minus the obstacles {l_c + 2 pi i n}:
   every obstacle lies on the same side of both graphs (so the vertical interpolation between them avoids the obstacles).
   Both are graphs over Re l >= Re l_b in the band |Im l - pi k0| <= |arg w|, w := (-1)^k0 u_b, with |arg w| <= |Im w|/Re w (Re w > 0).
   Side of an obstacle O = l_c + 2 pi i n with Re O >= Re l_b in the band: relative to P_b, O is above iff Im((-1)^k0 u_c) > Im w (on the circle
   |zeta| = |u_c| in the right half-plane the half-line Im zeta = Im w meets it once, and arg increases with Im); relative to S_b (directed from
   A = start to B = far end), O is above iff Im[(O - A) conj(B - A)] > 0.  All quantities in ball arithmetic (pinned vt-arith.wl), from the final
   run's start.m (bound by sha256 to the certified assembly) and the pinned e7-defdata.m.
   CONTROLS: the sides of P_b flipped (mismatch must be found); the far end moved to height pi (k0 + 1) (mismatch must be found). *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_, info_: ""] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l, If[info === "", "", "  " <> info]]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
PJ = Global`TCProj; WK = Global`TCWork;
sha[f_] := FileHash[f, "SHA256", All, "HexString"];
Print["e7-basis.wls   ", DateString[]];
Get[PJ <> "/cluster/e7-track-final/work/route2e7/cert7/tracker/vt-arith.wl"]; $VTBits = 300;
stF = PJ <> "/cluster/e7-track-final/results/start.m"; asmF = PJ <> "/cluster/e7-track-final/results/jobs/assembly.m";
ddF = PJ <> "/cluster/e7-track-final/work/route2e7/cert7/tracker/data/e7-defdata.m";
asm = Get[asmF]; st = Get[stF]; defd = Get[ddF];
chk["the final run's start.m is the file its certified assembly recorded (sha256); the assembly is certified on (0, 6]",
  sha[stF] === asm["inputs"]["start"] && TrueQ[asm["certified"]] && asm["range"] === {0, 6}];
chk["the definitions data are the pinned e7-defdata.m (sha256 371b13bb...)", sha[ddF] === "371b13bba8e72a6203bb413d71cd13dd907ed57434aef8f1b88810c5417d65f0"];
chk["the start piece ends at t = 1/10000 with eight balls and straight strings", st["tEnd"] === 1/10000 && Length[st["endBalls"]] == 8 && st["endBends"] === ConstantArray[{}, 8]];
labT = defd["labels"]; strings = defd["strings"]; ell = st["endBalls"]; pi = bPi[];
uB = bExp /@ ell;
chk["exp of the eight log balls succeeded", FreeQ[uB, $Failed]];
im[b_] := {Im[b[[1]]], b[[2]]}; re[b_] := {Re[b[[1]]], b[[2]]};
sgn[b_] := Which[Re[b[[1]]] - b[[2]] > 0, 1, Re[b[[1]]] + b[[2]] < 0, -1, True, 0];   (* certified sign of a real ball (centre real part) *)
imBall[b_] := {Im[b[[1]]], b[[2]]};
maxReLow = Max[Table[Re[e[[1]]] - e[[2]], {e, ell}]]; maxReUp = Max[Table[Re[e[[1]]] + e[[2]], {e, ell}]];
log50 = bLogR[50];
check[sp_, flipP_: False, farBall_: Automatic] := Module[{b = sp["label"], jo = sp["jo"], ns = sp["nStart"], k0 = sp["k0"], A, Bf, w, band, rows = {}, ok = True, nRel = 0},
   A = bAdd[ell[[jo]], bScale[pi, 2 I ns]];
   Bf = If[farBall === Automatic, bAdd[bAdd[log50, {(maxReLow + maxReUp)/2, (maxReUp - maxReLow)/2}], bScale[pi, I k0]], farBall];
   w = bScale[uB[[jo]], (-1)^k0];
   If[! (Re[w[[1]]] - w[[2]] > 0), Return[<|"ok" -> False, "why" -> "Re w not positive"|>, Module]];
   band = (Abs[Im[w[[1]]]] + w[[2]])/(Re[w[[1]]] - w[[2]]);       (* |arg w| <= |Im w|/Re w *)
   Do[If[! (c == jo && n == ns), Module[{O = bAdd[ell[[c]], bScale[pi, 2 I n]], hO, inBand, rel, sP, sS},
       hO = bSub[imBall[O], bScale[{Re[pi[[1]]], pi[[2]]}, k0]];                     (* Im O - pi k0, a real ball *)
       inBand = ! (Abs[hO[[1]]] - hO[[2]] > band);
       If[inBand,
        rel = Which[bAbsLow[uB[[c]]] > bAbsUp[uB[[jo]]], 1, bAbsUp[uB[[c]]] < bAbsLow[uB[[jo]]], -1, True, 0];   (* Re O >= Re l_b ? *)
        Which[rel == -1, Null,
         rel == 0, ok = False; AppendTo[rows, {labT[[c]], n, "undecided |u_c| vs |u_b|"}],
         True, nRel++;
         sP = (-1)^k0 sgn[imBall[bSub[uB[[c]], uB[[jo]]]]] If[flipP, -1, 1];
         sS = sgn[imBall[bMul[bSub[O, A], bConj[bSub[Bf, A]]]]];
         AppendTo[rows, {labT[[c]], n, sP, sS}];
         If[sP == 0 || sS == 0 || sP != sS, ok = False]]]]], {c, 8}, {n, ns - 3, ns + 3}];
   <|"ok" -> ok, "label" -> b, "band" -> N[band], "nRel" -> nRel, "rows" -> rows|>];
res = check /@ strings;
Do[Print["  label ", r["label"], ": band |Im l - pi k0| <= ", ScientificForm[r["band"], 3], ";  obstacles in the band to the right of the start: ", r["nRel"],
   ";  sides (label, lift, P_b, S_b): ", r["rows"]], {r, res}];
chk["for every label, every obstacle in the band to the right of the start lies strictly on the same side of P_b and S_b (certified): [P_b] = [S_b] at t = 1/10000",
  AllTrue[res, TrueQ[#["ok"]] &]];
chk["the check is not vacuous: some label has obstacles in its band to the right of its start", Total[res[[All, "nRel"]]] > 0, ToString[res[[All, "nRel"]]]];
ctrl["the sides of P_b flipped: a mismatch is found", ! AllTrue[check[#, True] & /@ strings, TrueQ[#["ok"]] &]];
(* control: for the string of 2' (one in-band obstacle, 4 at lift 1, to the right of its start) a far end placed at twice the obstacle's distance
   from the start and one height index lower; the segment then passes above the obstacle, which stays below P_b *)
ctrlFar = Module[{sp = SelectFirst[strings, #["label"] === "2'" &], jo, ns, k0, Ac, Oc},
   jo = sp["jo"]; ns = sp["nStart"]; k0 = sp["k0"];
   Ac = ell[[jo, 1]] + 2 Pi I ns; Oc = ell[[Position[labT, "4"][[1, 1]], 1]] + 2 Pi I 1;
   check[sp, False, {Rationalize[N[Re[Ac] + 2 (Re[Oc] - Re[Ac]), 40], 0] + I Rationalize[N[Pi (k0 - 1), 40], 0], 0}]];
ctrl["a far end placed past the in-band obstacle of string 2' and one height index lower: a mismatch is found", ! TrueQ[ctrlFar["ok"]] && ctrlFar["nRel"] > 0];
Put[<|"note" -> "e7-basis.wls: [P_b] = [S_b] at t = 1/10000 for all eight labels (certified sides)", "res" -> res, "checks" -> {nPass, nFail}|>, WK <> "/route2e7/rE7/data/e7-basis.m"];
Print[""]; Print["=== SUMMARY", tm[]]; Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"], Print["SOME CHECKS FAILED"]; Exit[1]];
