(* 2I (stage 6), adapted from checks/ref/bern-ref.wls (2T). Independent reference for stage 5 (Lean pilot M1): log Delta_c and D_X|_c = exp(-log Delta_c)
   through w^5 for the 2I line pairs, computed from the paper's GENERATING FUNCTION
   w Exp[w th]/(Exp[w]-1) = Sum B_m(th) w^m/m!  (no BernoulliB, no Mathlib).
   Compared with the literal tables logTable / DTable of TypeECRC/BI/HgDXBern.lean (copied below).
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

pairs = {{0, 0}, {1/2, 1 - 1/2}, {1/4, 1 - 1/4}, {1/3, 1 - 1/3}, {1/6, 1 - 1/6}, {1/5, 1 - 1/5}, {2/5, 1 - 2/5}, {1/10, 1 - 1/10}, {3/10, 1 - 3/10}};

(* the Lean tables of TypeECRC/BI/HgDXBern.lean, class order {1},{-1},[4],[3],[6],[5],[5'],[10],[10'] *)
leanLog = {{0, 1/6, 0, -1/180, 0, 1/630},
  {0, -1/12, 0, 7/1440, 0, -31/20160},
  {0, -1/48, 0, 7/23040, 0, -31/1290240},
  {0, -1/18, 0, 13/4860, 0, -121/153090},
  {0, 1/36, 0, -91/38880, 0, 3751/4898880},
  {0, 1/150, 0, -29/22500, 0, 4537/9843750},
  {0, -11/150, 0, 91/22500, 0, -12347/9843750},
  {0, 23/300, 0, -757/180000, 0, 399641/315000000},
  {0, -13/300, 0, 323/180000, 0, -157531/315000000}};
leanD = {{1, -1/6, 1/72, 31/6480, -139/155520, -9871/6531840},
  {1, 1/12, 1/288, -247/51840, -1003/2488320, 317887/209018880},
  {1, 1/48, 1/4608, -1003/3317760, -4027/637009920, 5128423/214035333120},
  {1, 1/18, 1/648, -463/174960, -1867/12597120, 1247983/1587237120},
  {1, -1/36, 1/2592, 3271/1399680, -13099/201553920, -38844511/50791587840},
  {1, -1/150, 1/45000, 26099/20250000, -104399/12150000000, -29397933007/63787500000000},
  {1, 11/150, 121/45000, -80569/20250000, -3588959/12150000000, 79315994357/63787500000000},
  {1, -23/300, 529/180000, 669133/162000000, -62399759/194400000000, -2564490195401/2041200000000000},
  {1, 13/300, 169/180000, -288503/162000000, -15087839/194400000000, 1017364498051/2041200000000000}};

refLog = coeffs[logDelta[#]] & /@ pairs;
refD = coeffs[dX[#]] & /@ pairs;
Print["reference log Delta_c (w^0..w^5): ", InputForm[refLog]];
Print["reference D_X|_c (w^0..w^5):     ", InputForm[refD]];

Do[check["log Delta class " <> ToString[c - 1] <> " lines " <> ToString[InputForm[pairs[[c]]]],
    refLog[[c]] === leanLog[[c]]], {c, 1, 9}];
Do[check["D_X class " <> ToString[c - 1] <> " lines " <> ToString[InputForm[pairs[[c]]]],
    refD[[c]] === leanD[[c]]], {c, 1, 9}];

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
check["control: ages of [5] and [5'] exchanged differ",
  coeffs[dX[{2/5, 3/5}]] =!= leanD[[6]]];
check["control: mismatched truncation (order 3 only) differs",
  coeffs[Normal[Series[Exp[-logDelta[{1/4, 3/4}]], {w, 0, 3}]]] =!= leanD[[3]]];

If[fails == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED (", fails, ")"]; Exit[1]];
