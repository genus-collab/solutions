(* Independent reference for stage 6 (Lean pilot M1), 2O: log Delta_c and D_X|_c = exp(-log Delta_c)
   through w^5 for the 2O line pairs (ages of lem:hgages), computed from the paper's GENERATING FUNCTION
   w Exp[w th]/(Exp[w]-1) = Sum B_m(th) w^m/m!  (no BernoulliB, no Mathlib), as lean/checks/ref/bern-ref.wls.
   Compared with the literal tables logTable / DTable of TypeECRC/BO/HgDXBern.lean (copied below).
   One PASS/FAIL line per check; nonzero exit on failure. *)

fails = 0;
check[name_, cond_] := If[TrueQ[cond], Print["PASS ", name], fails++; Print["FAIL ", name]];

maxOrd = 7;
gen = Series[w Exp[w th]/(Exp[w] - 1), {w, 0, maxOrd}];
bGen[m_Integer, t_] := Expand[m! SeriesCoefficient[gen, m]] /. th -> t;

logDelta[lines_List] := Sum[Sum[bGen[k + 1, t], {t, lines}]/((k + 1) k) w^k, {k, 1, 5}];
dX[lines_List] := Normal[Series[Exp[-logDelta[lines]], {w, 0, 5}]];
coeffs[p_] := Table[Coefficient[Expand[p], w, k], {k, 0, 5}];

(* class order {1},{-1},[4],[3],[6],[8],[8'],[4'] *)
ages = {0, 1/2, 1/4, 1/3, 1/6, 1/8, 3/8, 1/4};
pairs = Table[If[c == 1, {0, 0}, {ages[[c]], 1 - ages[[c]]}], {c, 8}];

leanLog = {{0, 1/6, 0, -1/180, 0, 1/630},
  {0, -1/12, 0, 7/1440, 0, -31/20160},
  {0, -1/48, 0, 7/23040, 0, -31/1290240},
  {0, -1/18, 0, 13/4860, 0, -121/153090},
  {0, 1/36, 0, -91/38880, 0, 3751/4898880},
  {0, 11/192, 0, -1313/368640, 0, 90941/82575360},
  {0, -13/192, 0, 1327/368640, 0, -91003/82575360},
  {0, -1/48, 0, 7/23040, 0, -31/1290240}};
leanD = {{1, -1/6, 1/72, 31/6480, -139/155520, -9871/6531840},
  {1, 1/12, 1/288, -247/51840, -1003/2488320, 317887/209018880},
  {1, 1/48, 1/4608, -1003/3317760, -4027/637009920, 5128423/214035333120},
  {1, 1/18, 1/648, -463/174960, -1867/12597120, 1247983/1587237120},
  {1, -1/36, 1/2592, 3271/1399680, -13099/201553920, -38844511/50791587840},
  {1, -11/192, 121/73728, 749633/212336640, -33203467/163074539520, -240096305213/219172181114880},
  {1, 13/192, 169/73728, -753367/212336640, -39603499/163074539520, 239735032843/219172181114880},
  {1, 1/48, 1/4608, -1003/3317760, -4027/637009920, 5128423/214035333120}};

refLog = coeffs[logDelta[#]] & /@ pairs;
refD = coeffs[dX[#]] & /@ pairs;
Print["reference log Delta_c (w^0..w^5): ", InputForm[refLog]];
Print["reference D_X|_c (w^0..w^5):     ", InputForm[refD]];

Do[check["log Delta class " <> ToString[c - 1] <> " lines " <> ToString[InputForm[pairs[[c]]]],
    refLog[[c]] === leanLog[[c]]], {c, 1, 8}];
Do[check["D_X class " <> ToString[c - 1] <> " lines " <> ToString[InputForm[pairs[[c]]]],
    refD[[c]] === leanD[[c]]], {c, 1, 8}];

check["B_1(th) = th - 1/2 from the generating function", Expand[bGen[1, th] - (th - 1/2)] === 0];
check["lem:hgages symbolic f through w^5",
  Expand[logDelta[{f, 1 - f}] - Sum[If[OddQ[k], 2 bGen[k + 1, f]/((k + 1) k), 0] w^k, {k, 1, 5}]] === 0];
check["Delta_c D_X|_c = 1 through w^5 (all classes)",
  AllTrue[pairs, Normal[Series[Exp[logDelta[#]] dX[#], {w, 0, 5}]] === 1 &]];
check["prefactor exponents: 1 on {1}, 0 on the twisted sectors",
  (Total[1/2 - #] & /@ pairs) === {1, 0, 0, 0, 0, 0, 0, 0}];

(* negative controls: each must differ from the Lean tables *)
check["control: ages of [8] and [8'] exchanged differ (log Delta of [8])",
  coeffs[logDelta[{3/8, 5/8}]] =!= leanLog[[6]]];
check["control: age shifted by 1/12 at f = 1/8 differs",
  coeffs[logDelta[{1/8 + 1/12, 7/8 - 1/12}]] =!= leanLog[[6]]];
check["control: Delta for Delta^-1 at f = 3/8 differs",
  coeffs[Normal[Series[Exp[logDelta[{3/8, 5/8}]], {w, 0, 5}]]] =!= leanD[[7]]];
check["control: even orders kept (2 x one line at 1/8) differs",
  coeffs[logDelta[{1/8, 1/8}]] =!= leanLog[[6]]];
check["control: mismatched truncation (order 3 only) differs",
  coeffs[Normal[Series[Exp[-logDelta[{1/8, 7/8}]], {w, 0, 3}]]] =!= leanD[[6]]];

If[fails == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED (", fails, ")"]; Exit[1]];
