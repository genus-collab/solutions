p = 127;
degree = 6;
reference = Environment["E8_REFERENCE_DIR"];
ref[name_] := FileNameJoin[{reference, name}];
fail[msg_] := (Print[msg]; Exit[1]);

(* Brini numbering: 1--2--3--4--5--6--7, with 8 attached to 3. *)
simple = IdentityMatrix[8];
cartan = 2 simple;
Do[
  {i, j} = edge;
  cartan[[i, j]] = cartan[[j, i]] = -1,
  {edge, {{1, 2}, {2, 3}, {3, 4}, {4, 5}, {5, 6}, {6, 7}, {3, 8}}}
];
fundWeights = Inverse[cartan];
roots = FixedPoint[
  Function[rr, Union[rr, Flatten[
    Table[r - (cartan[[i]].r) simple[[i]], {r, rr}, {i, 8}], 1]]],
  simple
];
If[Length[roots] != 240, fail["Root count differs from 240."]];
bound = (Total[Take[Reverse[Sort[#]], degree]] &) /@ Transpose[roots];

(* Enumerate the lower set of admissible monomials. *)
gridFrom[9, _] := {{}};
gridFrom[j_, remaining_] := Flatten[
  Table[Prepend[#, e] & /@ gridFrom[j + 1, remaining - e fundWeights[[j]]],
    {e, 0, Min[MapThread[Quotient, {remaining, fundWeights[[j]]}]]}], 1
];
grid = gridFrom[1, bound];
maxOrder = Max[Total /@ grid];
modulus = p^(maxOrder + 1);
Print["Grid points: ", Length[grid], ". Working modulus: ", modulus, "."];

loadWeights[dim_] := Module[{file, ints, rows, columns, mult, exponents},
  file = ref["Weights" <> ToString[dim] <> ".dat"];
  ints = ToExpression /@ StringCases[Import[file, "Text"],
    RegularExpression["-?[0-9]+"]];
  If[Mod[Length[ints], 9] != 0, fail["Unexpected weight format in " <> file]];
  rows = Partition[ints, 9];
  columns = Select[{1, 9}, Function[c,
    Min[rows[[All, c]]] > 0 && Total[rows[[All, c]]] == dim]];
  If[Length[columns] != 1, fail["Cannot identify multiplicities in " <> file]];
  mult = rows[[All, First[columns]]];
  exponents = Transpose[Delete[#, First[columns]] & /@ rows];
  {mult, exponents, ({Min[#], Max[#]} &) /@ exponents}
];

adj = loadWeights[248];
rep1 = loadWeights[3875];
rep8 = loadWeights[147250];

weightValues[q_, data_, m_] := Module[{powers},
  powers = MapThread[Function[{base, exponents, span},
    Table[PowerMod[base, e, m], {e, First[span], Last[span]}][[
      exponents - First[span] + 1
    ]]], {q, data[[2]], data[[3]]}];
  Fold[Mod[#1 #2, m] &, First[powers], Rest[powers]]
];
traceAt[q_, data_, m_] := Mod[data[[1]].weightValues[q, data, m], m];

exteriors[q_, m_, k_] := Module[{v, coeff},
  v = weightValues[q, adj, m];
  coeff = Prepend[ConstantArray[0, k], 1];
  Do[
    Do[coeff = Mod[coeff + v[[i]] Prepend[Most[coeff], 0], m],
      {adj[[1, i]]}],
    {i, Length[v]}
  ];
  Rest[coeff]
];

(* Evaluate the character coordinates using the three weight tables. *)
characters[q_, m_] := Module[{w, c1, c2, c3, c4, c5, c6, c7, c8},
  w = exteriors[q, m, 5];
  c7 = w[[1]];
  c6 = w[[2]] - c7;
  c5 = w[[3]] + c7 - c7^2;
  c4 = w[[4]] + c6 - c6 c7;
  c3 = w[[5]] + c7 - c5 c7 + 2 c6 c7 + c7^2 - c7^3;
  c1 = traceAt[q, rep1, m];
  c8 = traceAt[q, rep8, m];
  c2 = PowerMod[2, -1, m] (c1^2 - traceAt[Mod[q^2, m], rep1, m])
    + c1 - c1 c7 + c8;
  Mod[{c1, c2, c3, c4, c5, c6, c7, c8}, m]
];

(* Finite differences modulo p^2 give the Jacobian modulo p. *)
SeedRandom[822];
Do[
  base = RandomInteger[{1, p - 1}, 8];
  center = characters[base, modulus];
  jac = Transpose[Table[
    Mod[characters[base + p simple[[i]], p^2] - center, p^2]/p,
    {i, 8}]];
  determinant = Det[jac];
  If[Mod[determinant, p] != 0, Break[]],
  {32}
];
If[Mod[determinant, p] == 0, fail["No invertible Jacobian found."]];
jacInv = Mod[PowerMod[determinant, -1, p] (determinant Inverse[jac]), p];

lift[target_] := Module[{q = base, step, residual},
  For[step = p, step < modulus, step *= p,
    residual = Mod[target - characters[q, p step], p step]/step;
    If[!VectorQ[residual, IntegerQ], fail["Hensel lift lost a residue."]];
    q += step Mod[jacInv.residual, p];
  ];
  q
];

key[a_] := FromDigits[a, degree + 1];
samples = AssociationThread[
  key /@ grid,
  (Last[exteriors[lift[center + p #], modulus, degree]] &) /@ grid
];

difference[a_] := Total[Function[b,
  (-1)^Total[a - b] (Times @@ MapThread[Binomial, {a, b}]) samples[key[b]]
] /@ Tuples[(Range[0, #] &) /@ a]];

vars = Array[x, 8];
monomial[z_, a_] := Times @@ MapThread[Power, {z, a}];
term[a_] := Module[{d, divisor, coefficient},
  d = Mod[difference[a], modulus];
  divisor = p^Total[a];
  If[Mod[d, divisor] != 0, fail["A divided difference is not integral."]];
  coefficient = Mod[Quotient[d, divisor] PowerMod[Times @@ (Factorial /@ a), -1, p], p];
  coefficient monomial[vars - Mod[center, p], a]
];
result = PolynomialMod[Expand[Total[term /@ grid]], p];
signed[c_] := If[c > Quotient[p, 2], c - p, c];
Print["Balanced polynomial modulo ", p, ":"];
Print[InputForm[FromCoefficientRules[
  (First[#] -> signed[Last[#]]) & /@ CoefficientRules[result, vars], vars]]];

(* Only now read the saved coefficients. Read one row and seek to its nonzero exponents. *)
count = Quotient[FileByteCount[ref["DictFile.bin"]], 8];
If[FileByteCount[ref["SolFileE8.bin"]] != 120 count 8,
  fail["Reference binary lengths do not match the documented layout."]];
stream = OpenRead[ref["SolFileE8.bin"], BinaryFormat -> True];
SetStreamPosition[stream, (degree - 1) count 8];
oldCoefficients = BinaryReadList[stream, "Integer64", count, ByteOrdering -> -1];
Close[stream];
nonzero = Flatten[Position[oldCoefficients, _Integer?NonzeroQ, {1}, Heads -> False]];
dict = OpenRead[ref["DictFile.bin"], BinaryFormat -> True];
oldPolynomial = Total[Function[i,
  SetStreamPosition[dict, (i - 1) 8];
  oldCoefficients[[i]] monomial[vars, BinaryReadList[dict, "UnsignedInteger8", 8]]
] /@ nonzero];
Close[dict];

matches = PolynomialMod[Expand[result - oldPolynomial], p] === 0;
Print["Matches saved wedge^6 modulo ", p, ": ", matches];
If[!matches, Exit[1]];
