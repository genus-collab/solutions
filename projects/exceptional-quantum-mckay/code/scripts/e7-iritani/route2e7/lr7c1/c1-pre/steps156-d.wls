(* steps156-d.wls [t0=T] [FOLDER ...] -- agent c1-pre, stage C1 (E7): the EXACT assembly of Step 5 (labels on different levels) and of the
   Step 6 constant from the corner agents' bounds files.  Exact rational arithmetic only.  FOLDER as in steps156-c.wls (default: c1-node,
   c1-a12, c1-quart, c1-a3; mock = c1-pre/mock, a TEST of this script, never a proof).  T = the target t0 (default 5; exact, e.g. t0=6).
   D1  each file: Epoly a polynomial in one symbol s with non-negative exact rational coefficients and all exponents >= 2 g_b; gb, cb, lamstar
       against the corner table; t0 <= 6 exact; s0 exact rational with the certificate sum_{k<=60} (t0/2)^k/k! > 1/s0.
   D2  s0 := s0Of[T] (certified >= e^{-T/2}).  For each corner, among its files that pass D1 and have t0 <= T, the one with the smallest
       Ebar_p := Epoly_p(s0) (exact rational; E_p(t) <= Ebar_p for all t >= T since Epoly_p has non-negative coefficients).
   D3  Step 5 for every pair of corners on different levels with both corners covered: Ebar_a + Ebar_b < margin_ab (marginsFor of c1pre-lib.wl
       at T); the brief's design hypothesis Ebar_p <= 1/100; Step 6: Ebar_p < 3 < pi.  The C pair is the node agent's: not decided here.
   Controls: an Epoly with a term below the order 2 g_b; a negative coefficient; an s0 below e^{-5/2}; inflated Ebar on the smallest margin.
   Run history: run 1 (logs/steps156-d-default-run1.log) had a control built wrong (it subtracted s^(2 g + 3), which is not a negative
   coefficient when Epoly already has a coefficient >= 1 there); fixed.  Run 2 kept only the first file of each corner; replaced by D2. *)
Get[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]] <> "c1pre-lib.wl"];
e7c1Dir = StringReplace[ParentDirectory[c1Dir], "\\" -> "/"] <> "/";
argsD = Rest[$ScriptCommandLine];
t0T = 5;
Do[If[StringStartsQ[x, "t0="], t0T = ToExpression[StringDrop[x, 3]]], {x, argsD}];
argsD = Select[argsD, ! StringStartsQ[#, "t0="] &];
folders = If[argsD === {}, {"c1-node", "c1-a12", "c1-quart", "c1-a3"}, argsD];
folderPath[f_] := Which[f === "mock", c1Dir <> "mock", StringStartsQ[f, "C:" | "c:" | "/" | "G:"], f, True, e7c1Dir <> f];
Print["steps156-d.wls   ", DateString[], "   target t0 = ", t0T, "   bounds folders ", folders];
If[! (Head[t0T] === Rational || IntegerQ[t0T]) || t0T > 6, Print["FAIL  the target t0 must be an exact rational <= 6"]; Exit[1]];
userSym[e_] := Union[Cases[e, _Symbol?(! MemberQ[{"System`"}, Context[#]] &), {0, Infinity}, Heads -> False]];

section["D1  the bounds files"];
encFiles = Flatten[Table[Module[{d = folderPath[f] <> "/data/"}, If[DirectoryQ[d], FileNames["enc-*.m", d], {}]], {f, folders}]];
Print["  bounds files found: ", Length[encFiles]];
encList = {}; isMock = False;
Do[Module[{a = Quiet[Get[f]], p},
   If[! AssociationQ[a], Print["  WARNING: ", f, " is not an Association; skipped"]; Continue[]];
   p = Which[MemberQ[cornerNames, a["corner"]], a["corner"], KeyExistsQ[cornerOfLabel, a["label"]], cornerOfLabel[a["label"]], True, $Failed];
   If[p === $Failed, Print["  NOTE: ", f, ": no recognised corner or label key (an auxiliary file?); skipped"]; Continue[]];
   If[StringContainsQ[ToString[a["note"]], "MOCK"], isMock = True];
   AppendTo[encList, Join[a, <|"cornerKey" -> p, "file" -> f, "tag" -> p <> " [" <> FileNameTake[f] <> "]"|>]]; Print["  ", p, " <- ", f, "   sha256 ", StringTake[IntegerString[FileHash[f, "SHA256"], 16, 64], 16], "..."]], {f, encFiles}];
If[isMock, Print["  *** MOCK FILES PRESENT: this run tests the script; it proves nothing ***"]];
If[encList === {}, Print["  NO ENCLOSURE FILES FOUND: nothing to assemble (no verdict; exit code 2)"]; Exit[2]];
validEpoly[Ep_, g_] := Module[{sv = userSym[Ep], cr},
   Length[sv] == 1 && PolynomialQ[Ep, First[sv]] && (cr = CoefficientRules[Ep, sv]; AllTrue[cr, (Head[#[[2]]] === Rational || IntegerQ[#[[2]]]) && #[[2]] >= 0 && #[[1, 1]] >= 2 g &])];
s0Certified[t0_, s0_] := (Head[t0] === Rational || IntegerQ[t0]) && (Head[s0] === Rational || IntegerQ[s0]) && 0 < s0 < 1 && Sum[(t0/2)^k/k!, {k, 0, 60}] > 1/s0;
okFile = <||>;
Do[Module[{a = encList[[i]], c, p, tag, ok1, ok2, ok3, ok4},
   p = a["cornerKey"]; c = cor[p]; tag = a["tag"];
   ok1 = chk["D1 " <> tag <> ": Epoly is a polynomial in one symbol with non-negative exact rational coefficients, all exponents >= 2 g_b = " <> ToString[2 c["g"]], validEpoly[a["Epoly"], c["g"]]];
   ok2 = chk["D1 " <> tag <> ": gb = " <> ToString[c["g"], InputForm] <> " and lamstar = lambda*_p of the corner table", a["gb"] === c["g"] && KeyExistsQ[a, "lamstar"] && Expand[a["lamstar"] - c["lamStar"]] === 0];
   ok3 = If[KeyExistsQ[a, "cb"] && FreeQ[a["cb"], x_Symbol /; (Context[x] =!= "System`" && x =!= Global`r && x =!= Global`Qv)],
     chk["D1 " <> tag <> ": cb = c_p of the corner table", Expand[a["cb"] - c["c"]] === 0],
     Print["  (", tag, ": cb not given in the symbols Qv[k], r; not compared)"]; True];
   ok4 = chk["D1 " <> tag <> ": t0 = " <> ToString[a["t0"], InputForm] <> " <= 6 exact, s0 = " <> ToString[a["s0"], InputForm] <> " certified >= e^{-t0/2} (exact partial sum)", a["t0"] <= 6 && s0Certified[a["t0"], a["s0"]]];
   okFile[i] = ok1 && ok2 && ok3 && ok4], {i, Length[encList]}];

section["D2  the target t0, s0, and the file used for each corner"];
mr = marginsFor[t0T, levTab, chk];
s0c = mr["s0"];
use = <||>; Ebar = <||>;
Do[Module[{cand = Select[Range[Length[encList]], encList[[#]]["cornerKey"] === p && TrueQ[okFile[#]] && encList[[#]]["t0"] <= t0T &], vals, best},
   If[cand === {}, Print["  ", StringPadRight[p, 6], " no valid file with t0 <= ", t0T, " (pending)"]; Continue[]];
   vals = (encList[[#]]["Epoly"] /. First[userSym[encList[[#]]["Epoly"]]] -> s0c) & /@ cand;
   best = cand[[First[Ordering[vals, 1]]]];
   use[p] = encList[[best]]; Ebar[p] = Min[vals];
   Print["  ", StringPadRight[p, 6], " uses ", encList[[best]]["tag"], " (t0 = ", encList[[best]]["t0"], "):  Ebar_p = Epoly_p(s0) = ", sfE[Ebar[p]], If[Length[cand] > 1, "   (" <> ToString[Length[cand]] <> " valid files; the smallest Ebar is used)", ""]]],
  {p, cornerNames}];
Print["  target t0 = ", t0T, ", s0 = ", s0c, " (certified)"];
If[Length[Ebar] > 0, chk["D2: every Ebar_p used is an exact non-negative rational (Epoly_p has non-negative coefficients, so E_p(t) <= Ebar_p for all t >= t0)", AllTrue[Values[Ebar], (Head[#] === Rational || IntegerQ[#]) && # >= 0 &]]];

section["D3  Step 5 (different levels) and the Step 6 constant"];
Module[{have = Keys[Ebar], done, pend},
  done = Select[mr["pairs"], MemberQ[have, #["a"]] && MemberQ[have, #["b"]] &];
  pend = Complement[mr["pairs"], done];
  Do[chk["D3: " <> pr["a"] <> " (" <> pr["labelA"] <> ", level " <> ToString[pr["La"]] <> ") and " <> pr["b"] <> " (" <> pr["labelB"] <> ", level " <> ToString[pr["Lb"]] <>
     "): Ebar_a + Ebar_b = " <> sfE[Ebar[pr["a"]] + Ebar[pr["b"]]] <> " < margin " <> sfE[pr["margin"]] <> " (exact): D_a(t), D_b(t) disjoint for all t >= " <> ToString[t0T],
     Ebar[pr["a"]] + Ebar[pr["b"]] < pr["margin"]], {pr, done}];
  Print["  pairs decided: ", Length[done], " of 27;  pending (a corner not covered): ", Length[pend], If[pend === {}, "", " " <> ToString[{#["a"], #["b"]} & /@ pend]]];
  Do[chk["D3 " <> p <> ": Step 6 constant: Ebar_p < 3 < pi (so |Log rho_p| < pi and the lift integer is constant)", Ebar[p] < 3], {p, have}];
  Do[Print["  ", StringPadRight[p, 6], " the brief's design hypothesis Ebar_p <= 1/100: ", If[Ebar[p] <= 1/100, "holds", "DOES NOT HOLD (the margins above decide Step 5)"], " (Ebar_p = ", sfE[Ebar[p]], ")"], {p, have}];
  Print["  C pair (C-, C+, level 102): NOT decided here (the node agent's separation)"];
  Print["  STEP 5 (different levels) ", If[pend === {} && AllTrue[done, Ebar[#["a"]] + Ebar[#["b"]] < #["margin"] &], "ESTABLISHED for all 27 pairs for t >= " <> ToString[t0T], "NOT YET COMPLETE"],
   If[isMock, "   [MOCK RUN: a test of the script, not a proof]", ""]]];

section["D4  controls"];
Module[{a = First[encList], p, g, Ep, sv},
  p = a["cornerKey"]; g = cor[p]["g"]; Ep = a["Epoly"]; sv = First[userSym[Ep]];
  ctrl["D4: an Epoly with an extra term of order 2 g_b - 1 (" <> p <> ") is rejected", ! validEpoly[Ep + sv^(2 g - 1), g]];
  ctrl["D4: an Epoly with a negative coefficient (" <> p <> ": - s^(deg + 1) added) is rejected", ! validEpoly[Ep - sv^(Exponent[Ep, sv] + 1), g]]];
ctrl["D4: s0 = 82084/1000000 (below e^{-5/2}) is not certified for t0 = 5", ! s0Certified[5, 82084/1000000]];
Module[{pm = First[MinimalBy[mr["pairs"], #["margin"] &]], Ebad},
  Ebad = Join[AssociationThread[cornerNames, ConstantArray[0, 8]], Ebar];
  Ebad[pm["a"]] = pm["margin"]/2; Ebad[pm["b"]] = pm["margin"]/2;
  ctrl["D4: with Ebar = margin/2 on both corners of the smallest margin (" <> pm["a"] <> ", " <> pm["b"] <> ") the separation inequality fails (it is strict)", ! (Ebad[pm["a"]] + Ebad[pm["b"]] < pm["margin"])]];
summaryExit[];
