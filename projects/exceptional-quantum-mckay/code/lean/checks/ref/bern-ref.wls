(* Independent reference for stage 5 (Lean pilot M1): log Delta_c and D_X|_c = exp(-log Delta_c)
   through w^5 for the 2T line pairs, computed from the paper's GENERATING FUNCTION
   w Exp[w th]/(Exp[w]-1) = Sum B_m(th) w^m/m!  (no BernoulliB, no Mathlib).
   Compared with the literal tables logTable / DTable of TypeECRC/BT/HgDXBern.lean (copied below).
   One PASS/FAIL line per check; nonzero exit on failure. *)

fails = 0;
check[name_, cond_] := If[TrueQ[cond], Print["PASS ", name], fails++; Print["FAIL ", name]];

maxOrd = 7;
gen = Series[w Exp[w th]/(Exp[w] - 1), {w, 0, maxOrd}];
(* B_m(th) from the generating function: m! times the coefficient of w^m *)
bGen[m_Integer, t_] := Expand[m! SeriesCoefficient[gen, m]] /. th -> t;

(* eq:Deltafinal per sector: log Delta = sum_{k>=1} sum_l B_{k+1}(th_l)/((k+1)k) w^k, through w^5 *)
logDelta[lines_List] := Sum[Sum[bGen[k + 1, t], {t, lines}]/((k + 1) k) w^k, {k, 1, 5}];
dX[lines_List] := Normal[Series[Exp[-logDelta[lines]], {w, 0, 5}]];
coeffs[p_] := Table[Coefficient[Expand[p], w, k], {k, 0, 5}];

pairs = {{0, 0}, {1/2, 1/2}, {1/4, 3/4}, {1/3, 2/3}, {1/3, 2/3}, {1/6, 5/6}, {1/6, 5/6}};

(* the Lean tables, class order {1},{-1},[4],[3],[3'],[6],[6'] *)
leanLog = {{0, 1/6, 0, -1/180, 0, 1/630},
  {0, -1/12, 0, 7/1440, 0, -31/20160},
  {0, -1/48, 0, 7/23040, 0, -31/1290240},
  {0, -1/18, 0, 13/4860, 0, -121/153090},
  {0, -1/18, 0, 13/4860, 0, -121/153090},
  {0, 1/36, 0, -91/38880, 0, 3751/4898880},
  {0, 1/36, 0, -91/38880, 0, 3751/4898880}};
leanD = {{1, -1/6, 1/72, 31/6480, -139/155520, -9871/6531840},
  {1, 1/12, 1/288, -247/51840, -1003/2488320, 317887/209018880},
  {1, 1/48, 1/4608, -1003/3317760, -4027/637009920, 5128423/214035333120},
  {1, 1/18, 1/648, -463/174960, -1867/12597120, 1247983/1587237120},
  {1, 1/18, 1/648, -463/174960, -1867/12597120, 1247983/1587237120},
  {1, -1/36, 1/2592, 3271/1399680, -13099/201553920, -38844511/50791587840},
  {1, -1/36, 1/2592, 3271/1399680, -13099/201553920, -38844511/50791587840}};

refLog = coeffs[logDelta[#]] & /@ pairs;
refD = coeffs[dX[#]] & /@ pairs;
Print["reference log Delta_c (w^0..w^5): ", InputForm[refLog]];
Print["reference D_X|_c (w^0..w^5):     ", InputForm[refD]];

Do[check["log Delta class " <> ToString[c - 1] <> " lines " <> ToString[InputForm[pairs[[c]]]],
    refLog[[c]] === leanLog[[c]]], {c, 1, 7}];
Do[check["D_X class " <> ToString[c - 1] <> " lines " <> ToString[InputForm[pairs[[c]]]],
    refD[[c]] === leanD[[c]]], {c, 1, 7}];

(* convention: B_1(th) = th - 1/2, B_0 = 1 *)
check["B_1(th) = th - 1/2 from the generating function", Expand[bGen[1, th] - (th - 1/2)] === 0];
check["B_0 = 1", bGen[0, th] === 1];
(* the explicit polynomials used in Lean (bern_two, bern_four, bern_six) *)
check["B_2 polynomial", Expand[bGen[2, x] - (x^2 - x + 1/6)] === 0];
check["B_4 polynomial", Expand[bGen[4, x] - (x^4 - 2 x^3 + x^2 - 1/30)] === 0];
check["B_6 polynomial", Expand[bGen[6, x] - (x^6 - 3 x^5 + 5/2 x^4 - 1/2 x^2 + 1/42)] === 0];
(* lem:hgages for symbolic f, through w^5: even orders vanish, odd orders 2 B_{k+1}(f)/((k+1)k) *)
check["lem:hgages symbolic f through w^5",
  Expand[logDelta[{f, 1 - f}] - Sum[If[OddQ[k], 2 bGen[k + 1, f]/((k + 1) k), 0] w^k, {k, 1, 5}]] === 0];
(* prefactor exponents sum_l (1/2 - th_l) *)
check["prefactor exponent (0,0) = 1", Total[1/2 - {0, 0}] === 1];
check["prefactor exponent (f,1-f) = 0", Simplify[Total[1/2 - {f, 1 - f}]] === 0];
(* Delta * D = 1 through w^5 *)
check["Delta_c D_X|_c = 1 through w^5 (all classes)",
  AllTrue[pairs, Normal[Series[Exp[logDelta[#]] dX[#], {w, 0, 5}]] === 1 &]];

(* negative controls: each must differ from the Lean tables *)
check["control: age shifted by 1/12 at f = 1/4 differs",
  coeffs[logDelta[{1/4 + 1/12, 3/4 - 1/12}]] =!= leanLog[[3]]];
check["control: Delta for Delta^-1 at f = 1/4 differs",
  coeffs[Normal[Series[Exp[logDelta[{1/4, 3/4}]], {w, 0, 5}]]] =!= leanD[[3]]];
check["control: even orders kept (2 x one line at 1/4) differs",
  coeffs[logDelta[{1/4, 1/4}]] =!= leanLog[[3]]];
check["control: mismatched truncation (order 3 only) differs",
  coeffs[Normal[Series[Exp[-logDelta[{1/4, 3/4}]], {w, 0, 3}]]] =!= leanD[[3]]];

If[fails == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED (", fails, ")"]; Exit[1]];
